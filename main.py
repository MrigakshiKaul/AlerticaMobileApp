import os
import subprocess
import threading
import time
import io
import numpy as np
import librosa
import soundfile as sf
import speech_recognition as sr
from flask import Flask, request
from twilio.rest import Client
from twilio.twiml.voice_response import VoiceResponse
from pydub import AudioSegment

# ----------------------------
# Configuration (Environment Variables)
# ----------------------------
TWILIO_SID = os.getenv("TWILIO_SID")
TWILIO_AUTH_TOKEN = os.getenv("TWILIO_AUTH_TOKEN")
TWILIO_PHONE_NUMBER = os.getenv("TWILIO_PHONE_NUMBER")
USER_PHONE_NUMBER = os.getenv("USER_PHONE_NUMBER")

required_settings = {
    "TWILIO_SID": TWILIO_SID,
    "TWILIO_AUTH_TOKEN": TWILIO_AUTH_TOKEN,
    "TWILIO_PHONE_NUMBER": TWILIO_PHONE_NUMBER,
    "USER_PHONE_NUMBER": USER_PHONE_NUMBER,
}
missing_settings = [name for name, value in required_settings.items() if not value]
if missing_settings:
    raise RuntimeError(
        "Missing required environment variables: " + ", ".join(missing_settings)
    )

# Default NGROK_URL; will be updated dynamically if ngrok is running
NGROK_URL = os.getenv("NGROK_URL", "http://localhost:5000")

# In-memory storage for user PINs
USER_PINS = {USER_PHONE_NUMBER: os.getenv("USER_PIN", "1234")}

# Emergency keywords and file directory for help samples
EMERGENCY_WORDS = ["help", "stop", "danger", "emergency", "police"]
HELP_SAMPLES_DIR = "./help_samples/"

# ----------------------------
# Twilio Client Setup
# ----------------------------
client = Client(TWILIO_SID, TWILIO_AUTH_TOKEN)

# ----------------------------
# Flask App for Bot Verification
# ----------------------------
app = Flask(__name__)

@app.route("/voice", methods=["GET", "POST"])
def voice_response():
    """Handles user response when the call is answered."""
    response = VoiceResponse()
    response.say("Press 1 if you are safe. Press 0 if you need help.", voice="alice")
    response.gather(num_digits=1, action="/verify_response", method="POST")
    return str(response)

@app.route("/verify_response", methods=["POST"])
def verify_response():
    """Processes the key press and asks for a 4-digit PIN if safe."""
    digit = request.form.get("Digits")
    response = VoiceResponse()
    if digit == "1":
        gather = response.gather(num_digits=4, action="/check_pin", method="POST")
        gather.say("Please enter your 4-digit security code.", voice="alice")
        return str(response)
    elif digit == "0":
        response.say("Emergency alert activated. Help is on the way!", voice="alice")
        # Additional emergency logic can be added here.
        return str(response)
    else:
        response.say("Invalid input. Goodbye.", voice="alice")
        return str(response)

@app.route("/check_pin", methods=["POST"])
def check_pin():
    """Verifies the entered PIN and responds accordingly."""
    print(f"Full Request Data: {request.form}")
    user_phone = request.form.get("To")
    pin_entered = request.form.get("Digits", "").strip()
    response = VoiceResponse()
    if user_phone and user_phone in USER_PINS and USER_PINS[user_phone] == pin_entered:
        response.say("Identity verified. Thank you.", voice="alice")
    else:
        response.say("Incorrect PIN. Emergency alert activated.", voice="alice")
    return str(response)

@app.route("/status_callback", methods=["POST"])
def status_callback():
    """Handles call status updates from Twilio.
       If the call was not answered or failed, an emergency alert is triggered."""
    call_status = request.form.get("CallStatus")
    print(f"Call status: {call_status}")
    if call_status in ["no-answer", "failed", "busy"]:
        print("Emergency alert: User did not answer the call.")
        # Insert additional emergency handling logic here.
    return ("", 204)

# ----------------------------
# Utility Functions
# ----------------------------
def trigger_call():
    """Triggers an automated call to the user using the current NGROK_URL."""
    voice_url = f"{NGROK_URL}/voice"
    try:
        call = client.calls.create(
            to=USER_PHONE_NUMBER,
            from_=TWILIO_PHONE_NUMBER,
            url=voice_url,
            status_callback=f"{NGROK_URL}/status_callback",
            status_callback_method="POST"
        )
        print(f"Calling {USER_PHONE_NUMBER}... Call SID: {call.sid}")
    except Exception as e:
        print(f"Error triggering call: {e}")

def extract_audio_from_mp4(mp4_path):
    """Extracts audio from an mp4 file using ffmpeg and returns the path to the WAV file."""
    wav_path = mp4_path.rsplit(".", 1)[0] + ".wav"
    command = ["ffmpeg", "-y", "-i", mp4_path, wav_path]
    try:
        subprocess.run(command, check=True)
        print(f"Converted {mp4_path} to {wav_path}")
        return wav_path
    except Exception as e:
        print(f"Error converting {mp4_path}: {e}")
        return None

def load_help_samples():
    """Loads help samples from HELP_SAMPLES_DIR.
       Supports .wav, .m4a, and .mp4 files (mp4 files are converted to wav)."""
    help_samples = []
    for file in os.listdir(HELP_SAMPLES_DIR):
        if file.endswith((".wav", ".m4a", ".mp4")):
            file_path = os.path.join(HELP_SAMPLES_DIR, file)
            # Convert mp4 files
            if file.endswith(".mp4"):
                converted = extract_audio_from_mp4(file_path)
                if converted:
                    file_path = converted
            # Convert m4a to wav if necessary
            if file.endswith(".m4a"):
                wav_path = file_path.rsplit(".", 1)[0] + ".wav"
                if not os.path.exists(wav_path):
                    audio = AudioSegment.from_file(file_path, format="m4a")
                    audio.export(wav_path, format="wav")
                file_path = wav_path
            try:
                audio_data, sr = librosa.load(file_path, sr=None)
                mfcc = librosa.feature.mfcc(y=audio_data, sr=sr)
                help_samples.append(mfcc)
                print(f"Loaded sample: {file_path}")
            except Exception as e:
                print(f"Error loading sample {file_path}: {e}")
    print(f"Total help samples loaded: {len(help_samples)}")
    return help_samples

def match_with_samples(live_audio, help_samples):
    """Compares live audio MFCC with stored help samples to detect emergency voice patterns."""
    try:
        live_mfcc = librosa.feature.mfcc(y=live_audio, sr=44100)
    except Exception as e:
        print("Error processing live audio for MFCC:", e)
        return False
    for sample in help_samples:
        min_length = min(sample.shape[1], live_mfcc.shape[1])
        sample_resized = sample[:, :min_length]
        live_mfcc_resized = live_mfcc[:, :min_length]
        similarity = np.mean(np.abs(sample_resized - live_mfcc_resized))
        if similarity < 50:  # Adjust threshold as needed
            return True
    return False

def detect_scream(audio):
    """Detects a scream by analyzing loudness and high-pitch frequencies."""
    wav_data = io.BytesIO(audio.get_wav_data())
    try:
        y, sr = sf.read(wav_data)
    except Exception as e:
        print("Error reading audio data:", e)
        return False
    rms = librosa.feature.rms(y=y)[0]
    avg_loudness = np.mean(rms)
    spectral_centroid = librosa.feature.spectral_centroid(y=y, sr=sr)[0]
    avg_frequency = np.mean(spectral_centroid)
    print(f"Loudness: {avg_loudness:.5f}, Frequency: {avg_frequency:.2f}")
    LOUDNESS_THRESHOLD = 0.05
    FREQUENCY_THRESHOLD = 3000
    if avg_loudness > LOUDNESS_THRESHOLD and avg_frequency > FREQUENCY_THRESHOLD:
        return True
    return False

# ----------------------------
# Speech Recognition Process
# ----------------------------
def listen_continuously():
    """Continuously listens for emergency words, MFCC matches, or scream detection."""
    recognizer = sr.Recognizer()
    microphone = sr.Microphone()
    help_samples = load_help_samples()
    print("🎤 Listening for emergency triggers...")
    with microphone as source:
        recognizer.adjust_for_ambient_noise(source)
        print("Microphone is ready!")
        while True:
            try:
                print("Listening for speech...")
                audio = recognizer.listen(source)
                print("Processing speech...")
                try:
                    text = recognizer.recognize_google(audio).lower()
                    print(f"You said: {text}")
                    for word in EMERGENCY_WORDS:
                        if word in text:
                            print(f"Emergency word '{word}' detected! Triggering call...")
                            trigger_call()
                            break  # Prevent multiple triggers in the same loop
                except sr.UnknownValueError:
                    print("Could not understand audio.")
                except sr.RequestError as e:
                    print("Speech recognition service error:", e)
                
                # Check for MFCC-based emergency match
                audio_data = np.frombuffer(audio.frame_data, dtype=np.int16).astype(float)
                if match_with_samples(audio_data, help_samples):
                    print("Emergency voice match detected! Triggering call...")
                    trigger_call()
                
                # Check for scream detection
                if detect_scream(audio):
                    print("Scream detected! Triggering call...")
                    trigger_call()
            except Exception as e:
                print("Error in listening loop:", e)
            time.sleep(1)  # Prevent overly rapid looping

# ----------------------------
# Main Execution
# ----------------------------
if __name__ == "__main__":
    # Dynamically start ngrok tunnel and update NGROK_URL
    try:
        from pyngrok import ngrok
        tunnel = ngrok.connect(5000, "http")
        NGROK_URL = tunnel.public_url
        print(f"Ngrok tunnel started: {NGROK_URL}")
    except Exception as e:
        print("Error starting ngrok tunnel:", e)
    
    # Start the speech recognition listener in a separate thread
    sr_thread = threading.Thread(target=listen_continuously)
    sr_thread.daemon = True
    sr_thread.start()

    # Start the Flask server for handling calls and verification
    app.run(port=5000)

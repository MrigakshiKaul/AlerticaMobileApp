plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    
    // END: FlutterFire Configuration
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.my_app"  // Replace with your app's package name
    compileSdk = 36  // Use the highest required SDK version
    ndkVersion = "27.0.12077973"  // Use the required NDK version

    defaultConfig {
        applicationId = "com.example.my_app" // Replace with your actual package name
        minSdk = 24  // Adjust according to your app's needs
        targetSdk = 35  // Match compileSdk to avoid compatibility issues
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
    release {
        isMinifyEnabled = true  // Enable shrinking and obfuscation
        isShrinkResources = true // Enable resource shrinking
        signingConfig = signingConfigs.getByName("debug")
    }
}


    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = "11"
    }
}

flutter {
    source = "../.."
}

apply(plugin = "com.google.gms.google-services")
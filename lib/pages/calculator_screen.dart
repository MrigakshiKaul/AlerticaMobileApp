import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'home_page.dart';
import 'sos_page.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _displayExpression = '0';
  String _currentValue = '0';
  bool _shouldReplaceDisplay = true;

  // Secret codes to unlock hidden apps
  final String _secretCode = '987456321';
  final String _secretCode2 = '7415963'; // New secret code for SOS
  String _currentInput = '';

  // Glide typing data
  final Map<String, Offset> _buttonPositions = {};
  final List<String> _glideSequence = [];
  bool _isGliding = false;

  // UI customization variables - MODIFIED VALUES
  final double _rowSpacing = 0.0; // Reduced to 0 to eliminate vertical gaps
  final double _buttonPadding = 1.0; // Reduced for tighter buttons
  final double _displayPadding = 10.0; // Reduced padding around display
  final double _baseFontSize = 20.0; // Base font size for button text
  final double _displayFontSizeFactor =
      8.0; // Factor to calculate display font size based on screen width

  void _processInput(String buttonText) {
    setState(() {
      // Track input for secret code detection
      if (buttonText != '=' &&
          buttonText != 'AC' &&
          buttonText != 'sin' &&
          buttonText != 'cos' &&
          buttonText != 'tan' &&
          buttonText != 'ln' &&
          buttonText != 'lg' &&
          buttonText != '√x' &&
          buttonText != 'x²' &&
          buttonText != 'x^y' &&
          buttonText != 'x!' &&
          buttonText != '1/x' &&
          buttonText != 'π' &&
          buttonText != 'e' &&
          buttonText != 'deg') {
        _currentInput += buttonText;

        // Check if secret code for hidden app has been entered
        if (_currentInput.endsWith(_secretCode)) {
          // Navigate to hidden app
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const HomePage()),
          );
          return;
        }

        // Check if SOS secret code has been entered
        if (_currentInput.endsWith(_secretCode2)) {
          // Navigate to SOS page
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SOSPage()),
          );
          return;
        }

        // Limit stored input length for memory efficiency
        if (_currentInput.length > 20) {
          _currentInput = _currentInput.substring(_currentInput.length - 20);
        }
      } else {
        // Reset current input tracking on operation buttons
        if (buttonText == 'AC') {
          _currentInput = '';
        }
      }

      // Calculator functionality
      switch (buttonText) {
        case 'AC':
          _displayExpression = '0';
          _currentValue = '0';
          _shouldReplaceDisplay = true;
          break;
        case '=':
          try {
            // Store the expression for display
            String expression = _displayExpression;

            // Process the expression for calculation
            String processedExpression = expression
                .replaceAll('×', '*')
                .replaceAll('÷', '/')
                .replaceAll('π', math.pi.toString())
                .replaceAll('e', math.e.toString());

            // Evaluate the expression
            dynamic result = _evaluateExpression(processedExpression);

            // Format and display the result
            if (result is double) {
              if (result == result.roundToDouble()) {
                _displayExpression = result.toInt().toString();
              } else {
                _displayExpression = result.toString();
              }
            } else {
              _displayExpression = result.toString();
            }

            _currentValue = _displayExpression;
            _shouldReplaceDisplay = true;
          } catch (e) {
            _displayExpression = 'Error';
            _currentValue = '0';
            _shouldReplaceDisplay = true;
          }
          break;
        case '+':
        case '-':
        case '×':
        case '÷':
        case '%':
        case '(':
        case ')':
          // For operators, just append them to the display
          if (_displayExpression == '0' || _displayExpression == 'Error') {
            if (buttonText == '-') {
              _displayExpression = buttonText;
            } else if (buttonText == '(') {
              _displayExpression = buttonText;
            } else {
              _displayExpression = '0$buttonText';
            }
          } else {
            _displayExpression += buttonText;
          }
          _shouldReplaceDisplay = false;
          break;
        case '.':
          // Handle decimal point
          if (_shouldReplaceDisplay) {
            _displayExpression += '0.';
            _shouldReplaceDisplay = false;
          } else if (!_currentValue.contains('.')) {
            _displayExpression += '.';
          }
          break;
        case 'sin':
          _applyFunction('sin(');
          break;
        case 'cos':
          _applyFunction('cos(');
          break;
        case 'tan':
          _applyFunction('tan(');
          break;
        case 'ln':
          _applyFunction('ln(');
          break;
        case 'lg':
          _applyFunction('log(');
          break;
        case '√x':
          _applyFunction('sqrt(');
          break;
        case 'x²':
          if (_displayExpression == '0') {
            _displayExpression = '0^2';
          } else {
            _displayExpression += '^2';
          }
          break;
        case 'x^y':
          if (_displayExpression == '0') {
            _displayExpression = '0^';
          } else {
            _displayExpression += '^';
          }
          break;
        case 'x!':
          if (_displayExpression == '0') {
            _displayExpression = '0!';
          } else {
            _displayExpression += '!';
          }
          break;
        case '1/x':
          if (_displayExpression == '0') {
            _displayExpression = '1/0';
          } else {
            _displayExpression = '1/($_displayExpression)';
          }
          break;
        case 'π':
          if (_shouldReplaceDisplay || _displayExpression == '0') {
            _displayExpression = 'π';
          } else {
            _displayExpression += 'π';
          }
          _shouldReplaceDisplay = false;
          break;
        case 'e':
          if (_shouldReplaceDisplay || _displayExpression == '0') {
            _displayExpression = 'e';
          } else {
            _displayExpression += 'e';
          }
          _shouldReplaceDisplay = false;
          break;
        default:
          // Handle digits
          if (_displayExpression == '0' || _shouldReplaceDisplay) {
            _displayExpression = buttonText;
            _shouldReplaceDisplay = false;
          } else {
            _displayExpression += buttonText;
          }
          _currentValue =
              _shouldReplaceDisplay ? buttonText : _currentValue + buttonText;
      }
    });
  }

  void _applyFunction(String funcName) {
    if (_displayExpression == '0') {
      _displayExpression = funcName;
    } else if (_shouldReplaceDisplay) {
      _displayExpression += funcName;
    } else {
      _displayExpression = '$funcName$_displayExpression)';
    }
    _shouldReplaceDisplay = false;
  }

  // Improved expression evaluator
  dynamic _evaluateExpression(String expression) {
    try {
      // Basic implementation of a simple expression evaluator

      // Handle special functions first
      expression = _processSpecialFunctions(expression);

      // Simple evaluation of basic arithmetic
      if (expression.contains('+')) {
        List<String> parts = expression.split('+');
        double result = 0;
        for (String part in parts) {
          result += double.parse(part.trim());
        }
        return result;
      } else if (expression.contains('-') && !expression.startsWith('-')) {
        List<String> parts = expression.split('-');
        double result = double.parse(parts[0].trim());
        for (int i = 1; i < parts.length; i++) {
          result -= double.parse(parts[i].trim());
        }
        return result;
      } else if (expression.contains('*')) {
        List<String> parts = expression.split('*');
        double result = 1;
        for (String part in parts) {
          result *= double.parse(part.trim());
        }
        return result;
      } else if (expression.contains('/')) {
        List<String> parts = expression.split('/');
        double result = double.parse(parts[0].trim());
        for (int i = 1; i < parts.length; i++) {
          double divisor = double.parse(parts[i].trim());
          if (divisor == 0) {
            return 'Error';
          }
          result /= divisor;
        }
        return result;
      } else {
        // If no operations, just return the number
        return double.parse(expression);
      }
    } catch (e) {
      return 'Error';
    }
  }

  String _processSpecialFunctions(String expression) {
    // Basic implementation for some special functions
    try {
      // Handle square
      if (expression.contains('^2')) {
        List<String> parts = expression.split('^2');
        double base = double.parse(parts[0].trim());
        return (base * base).toString();
      }
      // Handle power
      else if (expression.contains('^')) {
        List<String> parts = expression.split('^');
        double base = double.parse(parts[0].trim());
        double exponent = double.parse(parts[1].trim());
        return math.pow(base, exponent).toString();
      }
      // Handle sqrt function
      else if (expression.startsWith('sqrt(') && expression.endsWith(')')) {
        String innerExpression = expression.substring(5, expression.length - 1);
        double value = double.parse(innerExpression);
        return math.sqrt(value).toString();
      }
      // Handle sin function
      else if (expression.startsWith('sin(') && expression.endsWith(')')) {
        String innerExpression = expression.substring(4, expression.length - 1);
        double value = double.parse(innerExpression);
        return math.sin(value).toString();
      }
      // Handle cos function
      else if (expression.startsWith('cos(') && expression.endsWith(')')) {
        String innerExpression = expression.substring(4, expression.length - 1);
        double value = double.parse(innerExpression);
        return math.cos(value).toString();
      }
      // Handle tan function
      else if (expression.startsWith('tan(') && expression.endsWith(')')) {
        String innerExpression = expression.substring(4, expression.length - 1);
        double value = double.parse(innerExpression);
        return math.tan(value).toString();
      }
      // Handle log function (base 10)
      else if (expression.startsWith('log(') && expression.endsWith(')')) {
        String innerExpression = expression.substring(4, expression.length - 1);
        double value = double.parse(innerExpression);
        return (math.log(value) / math.ln10).toString();
      }
      // Handle ln function (natural log)
      else if (expression.startsWith('ln(') && expression.endsWith(')')) {
        String innerExpression = expression.substring(3, expression.length - 1);
        double value = double.parse(innerExpression);
        return math.log(value).toString();
      }
    } catch (e) {
      // If any error occurs, return the original expression
      return expression;
    }

    // Return the original expression if no special function is found
    return expression;
  }

  // Function to check if the glide sequence matches a secret code
  void _checkGlideSequence() {
    // Convert glide sequence to a string
    String glideCodeString = _glideSequence.join();

    // Check if the glide sequence matches the secret code for hidden app
    if (glideCodeString == _secretCode) {
      // Navigate to hidden app
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    }

    // Check if the glide sequence matches the secret code for SOS
    if (glideCodeString == _secretCode2) {
      // Navigate to SOS page
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const SOSPage()),
      );
    }

    // Reset glide sequence
    _glideSequence.clear();
  }

  // Find which button is at the given position
  String? _getButtonAtPosition(Offset position) {
    String? closestButton;
    double minDistance = double.infinity;

    _buttonPositions.forEach((buttonText, buttonPosition) {
      double distance = (buttonPosition - position).distance;
      if (distance < minDistance && distance < 30) {
        // 30 is the threshold for detection
        minDistance = distance;
        closestButton = buttonText;
      }
    });

    return closestButton;
  }

  Widget _buildButton(
    String text, {
    Color textColor = Colors.white,
    Color buttonColor = Colors.grey,
    double fontSize = 24,
  }) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.all(_buttonPadding),
        child: LayoutBuilder(
          builder: (context, constraints) {
            double responsiveFontSize =
                fontSize * (MediaQuery.of(context).size.width / 400);
            responsiveFontSize = responsiveFontSize.clamp(12.0, fontSize);

            // Use a Builder to capture the button's position for glide detection.
            return Builder(
              builder: (context) {
                // Save the button position for glide detection after layout.
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  final RenderBox box = context.findRenderObject() as RenderBox;
                  final Offset position = box.localToGlobal(Offset.zero);
                  final Size size = box.size;
                  _buttonPositions[text] =
                      position + Offset(size.width / 2, size.height / 2);
                });

                return TextButton(
                  onPressed: () => _processInput(text),
                  style: TextButton.styleFrom(
                    backgroundColor:
                        _glideSequence.contains(text)
                            ? Colors.deepOrange
                            : buttonColor,
                    foregroundColor: textColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.all(1.8),
                      child: Text(
                        text,
                        style: TextStyle(
                          fontSize: responsiveFontSize,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get screen dimensions
    final screenWidth = MediaQuery.of(context).size.width;
    // Calculate responsive display font size
    final displayFontSize = (screenWidth / _displayFontSizeFactor).clamp(
      24.0,
      60.0,
    );

    return Scaffold(
      // Added explicit backgroundColor to make the component independent
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Display area - MODIFIED: Reduced flex to give more space to buttons
            Expanded(
              flex: 5, // Reduced from 2 to 1 to give more space to buttons
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(_displayPadding),
                alignment: Alignment.bottomRight,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  reverse: true,
                  child: Text(
                    _displayExpression,
                    style: TextStyle(
                      fontSize: displayFontSize,
                      fontWeight: FontWeight.w300,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            // Divider
            Divider(
              color: Colors.grey.shade800,
              thickness: 1.0,
              height: 1.0, // Minimize divider height
            ),
            // Button area - MODIFIED: Increased flex to give more space
            Expanded(
              flex: 6, // Increased from 7 to 8 to give more space to buttons
              child: GestureDetector(
                onPanDown: (details) {
                  _isGliding = true;
                  _glideSequence.clear();
                },
                onPanUpdate: (details) {
                  if (!_isGliding) return;

                  // Get the button at the current position
                  String? button = _getButtonAtPosition(details.globalPosition);

                  // Add the button to the glide sequence if it's not already there and it's a number
                  if (button != null &&
                      !_glideSequence.contains(button) &&
                      button.length == 1 &&
                      int.tryParse(button) != null) {
                    setState(() {
                      _glideSequence.add(button);
                    });
                  }
                },
                onPanEnd: (details) {
                  _isGliding = false;
                  _checkGlideSequence();
                },
                child: Column(
                  // Modified to use spaceBetween instead of spaceEvenly for tighter spacing
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // First row - scientific functions
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: _rowSpacing),
                        child: Row(
                          children: [
                            _buildButton(
                              '2nd',
                              buttonColor: Colors.black,
                              fontSize: 26,
                            ),
                            _buildButton(
                              'deg',
                              buttonColor: Colors.black,
                              fontSize: 26,
                            ),
                            _buildButton(
                              'sin',
                              buttonColor: Colors.black,
                              fontSize: 26,
                            ),
                            _buildButton(
                              'cos',
                              buttonColor: Colors.black,
                              fontSize: 26,
                            ),
                            _buildButton(
                              'tan',
                              buttonColor: Colors.black,
                              fontSize: 26,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Second row - scientific functions
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: _rowSpacing),
                        child: Row(
                          children: [
                            _buildButton(
                              'x^y',
                              buttonColor: Colors.black,
                              fontSize: 26,
                            ),
                            _buildButton(
                              'lg',
                              buttonColor: Colors.black,
                              fontSize: 26,
                            ),
                            _buildButton(
                              'ln',
                              buttonColor: Colors.black,
                              fontSize: 26,
                            ),
                            _buildButton(
                              '(',
                              buttonColor: Colors.black,
                              fontSize: 26,
                            ),
                            _buildButton(
                              ')',
                              buttonColor: Colors.black,
                              fontSize: 26,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Third row - scientific functions
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: _rowSpacing),
                        child: Row(
                          children: [
                            _buildButton(
                              '√x',
                              buttonColor: Colors.black,
                              fontSize: 18,
                            ),
                            _buildButton(
                              'AC',
                              buttonColor: const Color(0xFFF08F5F),
                              fontSize: 26,
                            ),
                            _buildButton(
                              '×',
                              buttonColor: const Color(0xFFF08F5F),
                              fontSize: 26,
                            ),
                            _buildButton(
                              '%',
                              buttonColor: const Color(0xFFF08F5F),
                              fontSize: 26,
                            ),
                            _buildButton(
                              '÷',
                              buttonColor: const Color(0xFFF08F5F),
                              fontSize: 26,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Fourth row
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: _rowSpacing),
                        child: Row(
                          children: [
                            _buildButton(
                              'x!',
                              buttonColor: Colors.black,
                              fontSize: 26,
                            ),
                            _buildButton('7'),
                            _buildButton('8'),
                            _buildButton('9'),
                            _buildButton(
                              '×',
                              buttonColor: const Color(0xFFF08F5F),
                              fontSize: 28,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Fifth row
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: _rowSpacing),
                        child: Row(
                          children: [
                            _buildButton(
                              '1/x',
                              buttonColor: Colors.black,
                              fontSize: 26,
                            ),
                            _buildButton('4'),
                            _buildButton('5'),
                            _buildButton('6'),
                            _buildButton(
                              '-',
                              buttonColor: const Color(0xFFF08F5F),
                              fontSize: 26,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Sixth row
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: _rowSpacing),
                        child: Row(
                          children: [
                            _buildButton(
                              'π',
                              buttonColor: Colors.black,
                              fontSize: 26,
                            ),
                            _buildButton('1'),
                            _buildButton('2'),
                            _buildButton('3'),
                            _buildButton(
                              '+',
                              buttonColor: const Color(0xFFF08F5F),
                              fontSize: 26,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Seventh row
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: _rowSpacing),
                        child: Row(
                          children: [
                            _buildButton(
                              '↻',
                              buttonColor: const Color(0xFFF08F5F),
                              fontSize: 26,
                            ),
                            _buildButton(
                              'e',
                              buttonColor: Colors.black,
                              fontSize: 26,
                            ),
                            _buildButton('0'),
                            _buildButton('.'),
                            _buildButton(
                              '=',
                              buttonColor: const Color(0xFFF08F5F),
                              fontSize: 26,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

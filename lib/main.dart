import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ironkey/app_theme.dart';
import 'package:ironkey/models/passoword_complexity.dart';
import 'package:ironkey/password_generator.dart';
import 'package:ironkey/password_type_enum.dart';
import 'package:ironkey/pin_password_generator.dart';
import 'package:ironkey/standard_passwor_generator.dart';

void main() {
  runApp(IronKeyApp());
}

class IronKeyApp extends StatelessWidget {
  const IronKeyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: IronKeyScreen(),
    );
  }
}

class IronKeyScreen extends StatefulWidget {
  const IronKeyScreen({super.key});

  @override
  State<IronKeyScreen> createState() => _IronKeyScreenState();
}

class _IronKeyScreenState extends State<IronKeyScreen> {
  final TextEditingController _passwordController = TextEditingController();

  int maxCharacters = 12;
  bool isEditable = false;

  bool includeUpperCase = true;
  bool includeLowercase = true;
  bool includeNumbers = true;
  bool includeSymbols = true;

  PasswordTypeEnum passwordTypeSelected = PasswordTypeEnum.pin;

  PasswordComplexity selectComplexity = PasswordComplexity.medium;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void copyPassword(String password) {
    Clipboard.setData(ClipboardData(text: password));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Senha copiada!')));
  }

  void generatePassword() {
    final PasswordGenerator generator;

    switch (passwordTypeSelected) {
      case PasswordTypeEnum.pin:
        generator = pinPasswordGenerator();
        break;
      case PasswordTypeEnum.standard:
        generator = StandardPasswordGenerator(
          includeLowercase: includeLowercase,
          includeUppercase: includeUpperCase,
          includeNumbers: includeNumbers,
          includeSymbols: includeSymbols,
        );
        break;
    }

    setState(() {
      _passwordController.text = generator.genarate(maxCharacters);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      ClipOval(
                        child: SizedBox(
                          width: 150,
                          height: 150,
                          child: Image.asset(
                            "assets/images/ironman.jpg",
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        "Sua senha segura",
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                        ),
                      ),
                      SizedBox(height: 16),
                      TextField(
                        enabled: isEditable,
                        controller: _passwordController,
                        maxLength: maxCharacters,
                        decoration: InputDecoration(
                          labelText: "Password",
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.lock),
                          suffixIcon: _passwordController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    copyPassword(_passwordController.text);
                                  },
                                  icon: Icon(Icons.copy),
                                )
                              : null,
                        ),
                      ),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text("tipo de senha"),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile(
                              value: PasswordTypeEnum.pin,
                              groupValue: passwordTypeSelected,
                              title: Text("PIN"),
                              onChanged: (value) {
                                setState(() {
                                  passwordTypeSelected = value!;
                                });
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile(
                              value: PasswordTypeEnum.standard,
                              groupValue: passwordTypeSelected,
                              title: Text("Padrão"),
                              onChanged: (value) {
                                setState(() {
                                  passwordTypeSelected = value!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),

                      Divider(color: colorScheme.outline),

                      Row(
                        children: [
                          Icon(isEditable ? Icons.lock_open : Icons.lock),
                          Text("Permite editar a senha?"),
                          Switch(
                            value: isEditable,
                            onChanged: (value) {
                              setState(() {
                                isEditable = value;
                              });
                            },
                          ),
                        ],
                      ),
                      Divider(color: colorScheme.outline),
                      SizedBox(height: 20),

                      if (isEditable) ...[
                        const SizedBox(height: 20),
                        DropdownButtonFormField<PasswordComplexity>(
                          value: selectComplexity,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Complexidade da senha',
                            border: OutlineInputBorder(),
                          ),
                          items: PasswordComplexity.values.map((complexity) {
                            return DropdownMenuItem(
                              value: complexity,
                              child: Text(complexity.title),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectComplexity = value!;
                              maxCharacters = selectComplexity.length;
                            });
                          },
                        ),

                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text("Tamanho da senha: $maxCharacters"),
                        ),

                        Slider(
                          value: maxCharacters.toDouble(),
                          min: 4,
                          max: 12,
                          onChanged: (value) {
                            setState(() {
                              maxCharacters = value.toInt();
                            });
                          },
                        ),

                        Row(
                          children: [
                            Expanded(
                              child: CheckboxListTile(
                                title: Text("Maiúsculas"),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                value: includeUpperCase,
                                onChanged: (value) {
                                  setState(() {
                                    includeUpperCase = value ?? false;
                                  });
                                },
                              ),
                            ),

                            Expanded(
                              child: CheckboxListTile(
                                title: Text("Minúsculas"),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                value: includeLowercase,
                                onChanged: (value) {
                                  setState(() {
                                    includeLowercase = value ?? false;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),

                        Row(
                          children: [
                            Expanded(
                              child: CheckboxListTile(
                                title: Text("Números"),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                value: includeNumbers,
                                onChanged: (value) {
                                  setState(() {
                                    includeNumbers = value ?? false;
                                  });
                                },
                              ),
                            ),

                            Expanded(
                              child: CheckboxListTile(
                                title: Text("Símbolos"),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                value: includeSymbols,
                                onChanged: (value) {
                                  setState(() {
                                    includeSymbols = value ?? false;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: generatePassword,
                  child: Text("Gerar senha"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

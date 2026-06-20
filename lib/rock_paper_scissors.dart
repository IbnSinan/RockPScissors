import 'package:flutter/material.dart';
import 'dart:math';

import 'package:rock_paper_scissors/resultscreen.dart';

enum Options { rock, paper, scissors }

final randomizer = Random();

class RockPaperScissors extends StatefulWidget {
  const RockPaperScissors({
    super.key,
  });

  @override
  State<RockPaperScissors> createState() {
    return _RockPaperScissorsState();
  }
}

class _RockPaperScissorsState extends State<RockPaperScissors> {
  bool _isUserwinner = false;
  bool _iscomputerwinner = false;
  var _computervalue = 0;
  var _uservalue = 0;
  var _userscore = 0;
  var _computerscore = 0;
  Image _image1 = Image.asset(
    'assets/images/image-3.jpg',
    width: 200,
  );
  Image _image2 = Image.asset(
    'assets/images/image-4.jpg',
    width: 200,
  );

  int get userscore {
    return _userscore;
  }

  int get computerscore {
    return _computerscore;
  }

  Options _selectedOption = Options.rock;

  @override
  Widget build(context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.cyan,
              Colors.deepPurpleAccent,
              Colors.pinkAccent,
              Colors.lightBlue,
              Colors.indigoAccent,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Column(
                    children: [
                      Text(
                        'Wanna Have Some Fun..?',
                        style: TextStyle(
                            fontSize: 34, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Text(
                        'Then Choose an Option..!',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Padding(padding: EdgeInsets.all(20)),
                      DropdownButton(
                        value: _selectedOption,
                        items: Options.values
                            .map(
                              (Options options) => DropdownMenuItem(
                                value: options,
                                child: Text(
                                  options.name.toUpperCase(),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() {
                            _selectedOption = value;
                          });
                          _uservalue = _selectedOption.index;
                        },
                        borderRadius: BorderRadius.circular(15),
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: Colors.black),
                        menuMaxHeight: 90,
                      ),
                      SizedBox(height: 44),
                      Row(
                        children: [
                          Column(
                            children: [
                              Text(
                                'Your Pick',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              _image1,
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                "Computer's Pick",
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              _image2,
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 44),
                      Row(
                        children: [
                          Column(
                            children: [
                              Padding(
                                padding: EdgeInsets.only(left: 20),
                                child: Text(
                                  'Your Score:$_userscore',
                                  style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w400),
                                ),
                              ),
                              Icon(_isUserwinner ? Icons.add_reaction : null),
                            ],
                          ),
                          SizedBox(
                            width: 40,
                          ),
                          Column(
                            children: [
                              Padding(
                                padding: EdgeInsets.only(right: 5),
                                child: Text(
                                  'Computer Score:$_computerscore',
                                  style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w400),
                                ),
                              ),
                              Icon(_iscomputerwinner
                                  ? Icons.add_reaction
                                  : null),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 17,
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Future.delayed(Duration(milliseconds: 500), () {
                            setState(() {
                              _computervalue = randomizer.nextInt(3);
                              if (_selectedOption.index == _computervalue) {
                                _computerscore = _computerscore;
                                _userscore = _userscore;
                              } else if ((_selectedOption.index == 0 &&
                                      _computervalue == 1) ||
                                  (_selectedOption.index == 1 &&
                                      _computervalue == 2) ||
                                  (_selectedOption.index == 2 &&
                                      _computervalue == 0)) {
                                _computerscore++;
                                _iscomputerwinner = true;
                                _isUserwinner = false;
                              } else if ((_selectedOption.index == 0 &&
                                      _computervalue == 2) ||
                                  (_selectedOption.index == 1 &&
                                      _computervalue == 0) ||
                                  (_selectedOption.index == 2 &&
                                      _computervalue == 1)) {
                                _userscore++;
                                _isUserwinner = true;
                                _iscomputerwinner = false;
                              }

                              _image1 = Image.asset(
                                  'assets/images/image-$_uservalue.jpg');
                              _image2 = Image.asset(
                                  'assets/images/image-$_computervalue.jpg');
                              if ((userscore >= 10) || computerscore >= 10) {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => Resultscreen(
                                        computerscore: computerscore,
                                        userscore: userscore),
                                  ),
                                );
                              }
                            });
                          });
                        },
                        child: Text(
                          "Let's Play...",
                          style: TextStyle(fontSize: 17),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

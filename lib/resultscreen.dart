import 'package:flutter/material.dart';
import 'package:rock_paper_scissors/rock_paper_scissors.dart';

class Resultscreen extends StatelessWidget {
  const Resultscreen(
      {super.key, required this.computerscore, required this.userscore});
  final dynamic userscore;
  final dynamic computerscore;
  @override
  Widget build(BuildContext context) {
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
              Text(
                userscore >= 10 ? 'Congratulations!!!' : 'Uh Oh...!',
                style: TextStyle(
                  fontSize: 40,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(
                height: 20,
              ),
              Text(
                  userscore >= 10
                      ? 'You won,   Well Done!!!'
                      : 'Computer Won!!    Better Luck Next Time.',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                  ),
                  ),
              SizedBox(
                height: 20,
              ),
              Row(
                children: [
                  SizedBox(width: 30,),
                  Text('Your Score: $userscore',style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                  ),
                  ),
                  SizedBox(width: 20,),
                  Text("Computer's Score $computerscore",style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                  ),),
                ],
              ),
               SizedBox(
                height: 20,
              ),
              Text(
                userscore >= 10
                    ? 'Wanna Play Again?'
                    : 'Try Your Luck Again...?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(
                height: 20,
              ),
              ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context)=>RockPaperScissors())
                    );
                  },
                  child: Text(
                    'Play Again',
                  ))
            ],
          ),
        ),
      ),
    );
  }
}

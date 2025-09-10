import 'package:flutter/material.dart';

class CappBar extends StatelessWidget implements PreferredSizeWidget{
  final String title;
  final bool backButton;
  final BuildContext context;
  const CappBar({
    required this.title,
    required this.context,
    this.backButton = false,
    super.key
  });


  Widget _child(){
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          backButton ? IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back, color: Colors.white),
          ) : SizedBox(width: 35),
          Text(
            title,
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold
            ),
          ),
          SizedBox(width: 35)
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: preferredSize.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.deepPurpleAccent,
            Colors.indigoAccent[700]!
          ]
        )
      ),
      child: _child(),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(100);
}
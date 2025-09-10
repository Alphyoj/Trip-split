import 'package:flutter/material.dart';

class SwipeableTile extends StatefulWidget {
  final Widget child;
  final List<SwipeAction> actions;
  final double actionWidth;

  const SwipeableTile({
    Key? key,
    required this.child,
    required this.actions,
    this.actionWidth = 80.0,
  }) : super(key: key);

  @override
  _SwipeableTileState createState() => _SwipeableTileState();
}

class SwipeAction {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  SwipeAction({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });
}

class _SwipeableTileState extends State<SwipeableTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _dragAmount = 0.0;
  double _maxDrag = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _maxDrag = widget.actionWidth * widget.actions.length;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragAmount -= details.primaryDelta!;
      _dragAmount = _dragAmount.clamp(-_maxDrag, 0.0);
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    if (_dragAmount < -_maxDrag / 2) {
      setState(() {
        _dragAmount = -_maxDrag; 
      });
    } else {
      _resetPosition();
    }
  }

  void _resetPosition() {
    setState(() {
      _dragAmount = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: _handleDragUpdate,
      onHorizontalDragEnd: _handleDragEnd,
      child: Stack(
        children: [
          
          Positioned.fill(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: widget.actions.map((action) {
                return InkWell(
                  onTap: () {
                    action.onTap();   
                    _resetPosition(); 
                  },
                  child: Container(
                    width: widget.actionWidth,
                    color: action.color,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(action.icon, color: Colors.white),
                        const SizedBox(height: 4),
                        Text(
                          action.label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          
          Transform.translate(
            offset: Offset(_dragAmount, 0.0),
            child: widget.child,
          ),
        ],
      ),
    );
  }
}

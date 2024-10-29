import 'package:flutter/material.dart';

typedef void CircleWidgetCallback(int circle);
class CircleWidget extends StatelessWidget {
  final int circleTotalCount;
  final int circleAvailableCount;
  final int circle;
  final CircleWidgetCallback? onRatingChanged;
  final Color? color;
  final Color? borderColor;
  final double? size;
  final bool allowHalfRating;
  final double spacing;

  CircleWidget({
    required this.circleTotalCount,
    required this.circleAvailableCount,
    required this.circle,
    this.onRatingChanged,
    this.color,
    this.borderColor,
    this.size,
    this.spacing = 0.0,
    this.allowHalfRating = true,
  });

  Widget buildStar(BuildContext context, int index) {
    Widget icon;

//    if (index >= circle) {
//      icon = Container(
//        decoration: BoxDecoration(color: Colors.red , shape: BoxShape.circle),
//        child: Center(
//          child: Container(padding: EdgeInsets.all(3) ,
//            child:   new Icon(
//              Icons.check,
//              color: color ?? Theme.of(context).primaryColor,
//              size: size ?? 25.0,
//            ),
//          ),),
//
//
//      );
//    } else if (index > circle - (allowHalfRating ? 0.5 : 1.0) &&
//        index < circle) {
//      icon = Container(
//        decoration: BoxDecoration(color: Colors.red , shape: BoxShape.circle),
//        child: Center(
//          child: Container(padding: EdgeInsets.all(3) ,
//            child:   new Icon(
//              Icons.check,
//              color: color ?? Theme.of(context).primaryColor,
//              size: size ?? 25.0,
//            ),
//          ),),
//
//
//      );
//    }

    if (index <= circleAvailableCount) {
      icon = Container(
        decoration: BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Container(
            padding: EdgeInsets.all(3),
            child: Icon(
              Icons.check,
              color: color ?? Theme.of(context).primaryColor,
              size: size ?? 25.0,
            ),
          ),
        ),
      );
    } else {
      icon = Container(
        decoration: BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Container(
            padding: EdgeInsets.all(3),
            child: Icon(
              Icons.clear,
              color: color ?? Theme.of(context).primaryColor,
              size: size ?? 25.0,
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        onRatingChanged?.call(index);
      },
      onHorizontalDragUpdate: (dragDetails) {
        RenderBox box = context.findRenderObject() as RenderBox;
        var _pos = box.globalToLocal(dragDetails.globalPosition);
        var i = _pos.dx / (size ?? 25);
        var newRating = allowHalfRating ? i : i.round();
        if (newRating > circleAvailableCount) {
          newRating = circleAvailableCount.toDouble();
        }
        if (newRating < 0) {
          newRating = 0.0;
        }
        onRatingChanged?.call(newRating.toInt());
      },
      child: icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Wrap(
        alignment: WrapAlignment.start,
        spacing: spacing,
        children: List.generate(
          circleTotalCount,
              (index) => buildStar(context, index + 1),
        ),
      ),
    );
  }
}

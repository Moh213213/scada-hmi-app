import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() => runApp(const MixerApp());

class MixerApp extends StatelessWidget {
  const MixerApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'MIXER SCADA - Ligne 1',
    theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: const Color(0xff061b12)),
    home: const MixerScreen(),
  );
}

class MixerScreen extends StatefulWidget {
  const MixerScreen({super.key});
  @override
  State<MixerScreen> createState() => _MixerScreenState();
}

class _MixerScreenState extends State<MixerScreen> {
  String selected = 'Ligne 1';
  bool showTouchZones = false;
  final Map<String, bool> states = {};

  void onTap(Offset p, Size size) {
    final x = p.dx / size.width * 1216;
    final y = p.dy / size.height * 1280;
    final hit = MixerPainter.hotspots.entries.where((e) => e.value.contains(Offset(x, y))).toList();
    if (hit.isNotEmpty) {
      setState(() {
        selected = hit.first.key;
        states[selected] = !(states[selected] ?? false);
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('$selected  •  ${states[selected] == true ? 'تفعيل تجريبي' : 'إيقاف تجريبي'}'),
        duration: const Duration(milliseconds: 900),
      ));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('MIXER SCADA  /  Ligne 1', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      backgroundColor: const Color(0xff18251d),
      actions: [
        IconButton(tooltip: 'إظهار مناطق اللمس', onPressed: () => setState(() => showTouchZones = !showTouchZones), icon: Icon(showTouchZones ? Icons.touch_app : Icons.grid_view)),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Center(child: Text('ALARM', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)))),
      ],
    ),
    body: LayoutBuilder(builder: (context, constraints) {
      final scale = math.min(constraints.maxWidth / 1216, constraints.maxHeight / 1280);
      final w = 1216 * scale, h = 1280 * scale;
      return Center(child: InteractiveViewer(
        minScale: 0.65, maxScale: 4, boundaryMargin: const EdgeInsets.all(100),
        child: SizedBox(width: w, height: h, child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) => onTap(d.localPosition, Size(w, h)),
          child: CustomPaint(painter: MixerPainter(showTouchZones: showTouchZones, states: states), size: Size(w, h)),
        )),
      ));
    }),
    bottomNavigationBar: Container(height: 34, color: const Color(0xff111b15), alignment: Alignment.center,
      child: const Text('واجهة تجريبية للرسم والتفاعل فقط — غير متصلة بوحدة PLC', style: TextStyle(fontSize: 11, color: Colors.orangeAccent))),
  );
}

class MixerPainter extends CustomPainter {
  MixerPainter({required this.showTouchZones, required this.states});
  final bool showTouchZones;
  final Map<String, bool> states;
  static const double W = 1216, H = 1280;
  static final Map<String, Rect> hotspots = {
    'الصومعة 1B401': const Rect.fromLTWH(110, 55, 205, 390),
    'وحدة الوزن 1B101': const Rect.fromLTWH(20, 455, 280, 150),
    'وحدة الوزن 1B102': const Rect.fromLTWH(1000, 175, 190, 150),
    'وحدة الوزن 1B103': const Rect.fromLTWH(775, 615, 180, 125),
    'وحدة الجرعات الوسطى': const Rect.fromLTWH(320, 415, 220, 150),
    'الماء H2O-1': const Rect.fromLTWH(555, 360, 430, 250),
    'الخلاط 1R201': const Rect.fromLTWH(120, 900, 430, 205),
    'لوحة تشغيل الخلاط': const Rect.fromLTWH(620, 850, 510, 245),
    'وحدة 1E201': const Rect.fromLTWH(235, 1110, 210, 145),
    'المحرك A301': const Rect.fromLTWH(540, 1110, 90, 150),
    'لوحة الضغط': const Rect.fromLTWH(625, 1130, 220, 105),
    'مجموعة صمامات التفريغ': const Rect.fromLTWH(980, 330, 220, 150),
  };

  final Paint p = Paint()..isAntiAlias = true;
  final Color bg = const Color(0xff075019), border = const Color(0xff101b13), pink = const Color(0xffd99bc9), pale = const Color(0xfff0d8ed), purple = const Color(0xff821b91), blue = const Color(0xff123be8), green = const Color(0xff009b27), yellow = const Color(0xffffdf28);
  void rect(Canvas c, double x, double y, double w, double h, Color color, {Color? stroke, double sw = 3, double radius = 0}) {
    p..color = color..style = PaintingStyle.fill;
    final r = RRect.fromRectAndRadius(Rect.fromLTWH(x,y,w,h), Radius.circular(radius)); c.drawRRect(r,p);
    if (stroke != null) { p..color = stroke..style = PaintingStyle.stroke..strokeWidth = sw; c.drawRRect(r,p); p.style = PaintingStyle.fill; }
  }
  void line(Canvas c, double x1,double y1,double x2,double y2,{Color color = const Color(0xff101b13), double sw=3}) { p..color=color..strokeWidth=sw..style=PaintingStyle.stroke; c.drawLine(Offset(x1,y1),Offset(x2,y2),p); p.style=PaintingStyle.fill; }
  void txt(Canvas c, String s, double x,double y,double size,{Color color=const Color(0xff130e16), bool bold=false, TextAlign align=TextAlign.left}) {
    final tp=TextPainter(text:TextSpan(text:s,style:TextStyle(fontSize:size,fontWeight:bold?FontWeight.bold:FontWeight.normal,color:color,fontFamily:'Arial')),textDirection:TextDirection.ltr,textAlign:align)..layout(); tp.paint(c,Offset(x,y));
  }
  void label(Canvas c,String s,double x,double y,double w,double h,{Color fill=pale,double fs=22}) { rect(c,x,y,w,h,fill,stroke:border,sw:3); txt(c,s,x+7,y+2,fs,bold:true); }
  void valve(Canvas c,double x,double y,{bool vertical=false,Color color=const Color(0xfff5f0ef)}) {
    final path=Path();
    if(vertical){path.moveTo(x-12,y-20);path.lineTo(x+12,y-20);path.lineTo(x,y);path.close();path.moveTo(x-12,y+20);path.lineTo(x+12,y+20);path.lineTo(x,y);path.close();}
    else {path.moveTo(x-22,y-12);path.lineTo(x,y);path.lineTo(x-22,y+12);path.close();path.moveTo(x+22,y-12);path.lineTo(x,y);path.lineTo(x+22,y+12);path.close();}
    p..color=color..style=PaintingStyle.fill; c.drawPath(path,p); p..color=border..style=PaintingStyle.stroke..strokeWidth=3; c.drawPath(path,p); p.style=PaintingStyle.fill;
  }
  void hopper(Canvas c,double x,double y,double w,double h,String id,Color color,{String value='0.0 kg'}) {
    final path=Path()..moveTo(x,y)..lineTo(x+w,y)..lineTo(x+w*.68,y+h*.68)..lineTo(x+w*.58,y+h*.82)..lineTo(x+w*.42,y+h*.82)..lineTo(x+w*.32,y+h*.68)..close();
    p..color=color..style=PaintingStyle.fill; c.drawPath(path,p); p..color=border..style=PaintingStyle.stroke..strokeWidth=4; c.drawPath(path,p); p.style=PaintingStyle.fill;
    txt(c,id,x+7,y+5,18,bold:true); rect(c,x+w*.19,y+h*.29,w*.62,30,pale,stroke:border,sw:2); txt(c,value,x+w*.25,y+h*.30,19,bold:true);
    rect(c,x+w*.45,y+h*.80,w*.10,19,const Color(0xff6d6070),stroke:border,sw:2);
    rect(c,x+w*.43,y+h*.70,w*.14,12,const Color(0xff00e92d),stroke:border,sw:2);
    p.color=const Color(0xffd7d1d5); c.drawCircle(Offset(x+w*.18,y+h*.70),9,p); c.drawCircle(Offset(x+w*.82,y+h*.70),9,p);
  }
  void panel(Canvas c,double x,double y,double w,double h,{Color fill=purple,bool mode=true,String top='M',String value1='0.0 kg',String value2='0.0 kg'}) {
    rect(c,x,y,w,h,fill,stroke:const Color(0xfff4e8f4),sw:4);
    if(mode){label(c,top,x+12,y+12,52,42,fill:yellow,fs:26); rect(c,x+72,y+12,52,42,pink,stroke:border); rect(c,x+137,y+12,52,42,pink,stroke:border); txt(c,'➜',x+143,y+11,29,bold:true); label(c,'Q',x+w-68,y+12,52,42,fill:pink,fs:26);}
    rect(c,x+10,y+66,w-20,30,pale,stroke:border,sw:2); txt(c,'◆↔',x+15,y+65,20); txt(c,value1,x+w*.46,y+66,22,bold:true);
    rect(c,x+10,y+97,w-20,30,pale,stroke:border,sw:2); txt(c,'▽',x+15,y+94,23); txt(c,value2,x+w*.46,y+97,22,bold:true);
    rect(c,x+10,y+h-25,w-20,15,const Color(0xffc8aeca),stroke:border,sw:1);
  }
  void bigSilo(Canvas c) {
    rect(c,115,58,185,304,const Color(0xffc6b5c2),stroke:border,sw:4,radius:5);
    rect(c,194,65,25,14,yellow,stroke:border,sw:2); rect(c,175,87,55,42,const Color(0xff9e8e9b),stroke:border,sw:3);
    final tri=Path()..moveTo(185,98)..lineTo(222,98)..lineTo(204,119)..close(); p..color=green..style=PaintingStyle.fill;c.drawPath(tri,p);p..color=border..style=PaintingStyle.stroke..strokeWidth=3;c.drawPath(tri,p);p.style=PaintingStyle.fill;
    txt(c,'1B401',166,155,24,color:pale,bold:true); txt(c,'Sable',160,201,23,color:pale,bold:true); rect(c,194,228,25,13,yellow,stroke:border,sw:2); label(c,'VS',175,267,65,32,fill:pink,fs:22); rect(c,200,342,24,15,pink,stroke:border,sw:2);
    final path=Path()..moveTo(118,360)..lineTo(300,360)..lineTo(258,410)..lineTo(160,410)..close(); p..color=pink..style=PaintingStyle.fill;c.drawPath(path,p);p..color=border..style=PaintingStyle.stroke..strokeWidth=4;c.drawPath(path,p);p.style=PaintingStyle.fill;
    line(c,160,410,160,430,color:pink,sw:8); line(c,258,410,258,430,color:pink,sw:8); valve(c,206,428);
    txt(c,'1H101',223,420,17,bold:true);
  }
  void mixer(Canvas c) {
    // machine body 1R201
    rect(c,132,908,398,166,const Color(0xff00651b),stroke:border,sw:5,radius:12);
    rect(c,145,937,370,111,const Color(0xff08752a),stroke:const Color(0xff62a65c),sw:4,radius:8);
    txt(c,'1R201',205,906,26,color:pale,bold:true); txt(c,'BRUCH',286,913,14,color:pale,bold:true);
    line(c,156,954,500,954,color:const Color(0xff83bd81),sw:6); line(c,156,1048,500,1048,color:const Color(0xff83bd81),sw:6);
    for(final x in [164.0,500.0]) { p.color=pale;c.drawCircle(Offset(x,966),17,p);p..color=border..style=PaintingStyle.stroke..strokeWidth=4;c.drawCircle(Offset(x,966),17,p);p.style=PaintingStyle.fill; p.color=pale;c.drawCircle(Offset(x,1013),12,p); }
    rect(c,214,986,68,54,pink,stroke:border,sw:3); txt(c,'0%',222,985,23,bold:true); txt(c,'0 A',220,1011,21,bold:true);
    rect(c,312,970,45,70,const Color(0xff07501a),stroke:border,sw:3); p.color=pale;c.drawCircle(const Offset(334,1028),17,p);p.color=border;c.drawCircle(const Offset(334,1028),8,p);
    valve(c,333,1084,vertical:true,color:green); rect(c,214,1070,240,35,const Color(0xff07501a),stroke:border,sw:3);
    for(final x in [173.0,501.0]) { p.color=pale;c.drawCircle(Offset(x,1082),12,p); }
    label(c,'0 A',48,952,77,30,fs:19); label(c,'0 A',542,952,77,30,fs:19);
    rect(c,76,1008,43,37,const Color(0xff00631d),stroke:border,sw:3); rect(c,87,1021,23,12,yellow,stroke:border,sw:2);
    rect(c,548,1008,43,37,const Color(0xff00631d),stroke:border,sw:3); rect(c,559,1021,23,12,yellow,stroke:border,sw:2);
    // sensors
    for(final x in [164.0,335.0,502.0]) { p.color=pale;c.drawCircle(Offset(x,1030),11,p);p.color=border;c.drawCircle(Offset(x,1030),5,p); }
    // top moisture/temp box
    rect(c,382,837,145,68,pink,stroke:border,sw:3); txt(c,'💧 2.71 %',389,839,24,bold:true); txt(c,'🌡 38.7°C',389,872,23,bold:true);
  }
  void lowerPanel(Canvas c) {
    rect(c,621,852,509,239,const Color(0xff007b1d),stroke:pale,sw:4);
    label(c,'M',637,864,53,38,fill:yellow,fs:25); label(c,'0',700,864,54,38,fs:24); rect(c,764,864,52,38,pink,stroke:border); rect(c,830,864,53,38,pink,stroke:border); txt(c,'↟',839,858,28,bold:true);
    rect(c,699,912,57,38,const Color(0xff08702a),stroke:border,sw:3);
    for(int i=0;i<3;i++){rect(c,638+i*66,957,55,36,pink,stroke:border,sw:2); txt(c,['⚒','⌁','▽'][i],642+i*66,954,26,bold:true);}
    rect(c,700,1000,58,63,pink,stroke:border,sw:3); txt(c,'◉',709,1001,29,bold:true); txt(c,'⚒',710,1032,24,bold:true);
    txt(c,'▤',901,864,30,color:pale); txt(c,'◷',901,897,29,color:pale); txt(c,'1',974,866,22,bold:true); txt(c,'0  /  0',972,906,22,bold:true);
    rect(c,903,938,218,17,const Color(0xff064c1b),stroke:border,sw:2);
    rect(c,902,965,218,111,pale,stroke:border,sw:3);
    for(int i=0;i<3;i++) rect(c,912+i*68,976,63,59,const Color(0xfffff5ff),stroke:border,sw:2);
    txt(c,'0',912,1040,22,bold:true); label(c,'ACK',800,1042,91,38,fill:const Color(0xfffa1740),fs:25);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save(); canvas.scale(size.width/W,size.height/H);
    rect(canvas,0,0,W,H,bg);
    // top cropped machine header / status row
    rect(canvas,0,0,W,22,const Color(0xffd9c4d7)); txt(canvas,'SYSTEME DE DOSAGE  •  MIXER  •  SN',12,0,17,bold:true);
    // left toolbar
    rect(canvas,22,35,67,65,pale,stroke:border,sw:4); rect(canvas,31,45,17,43,const Color(0xff153be7)); rect(canvas,49,45,17,43,const Color(0xfff5f5f5)); rect(canvas,67,45,14,43,const Color(0xffe32936));
    rect(canvas,22,108,59,57,pale,stroke:border,sw:4); txt(canvas,'◆',34,111,37,color:purple,bold:true);
    // title
    rect(canvas,368,62,230,72,const Color(0xff064414),stroke:border,sw:4); txt(canvas,'Ligne 1',397,75,43,bold:true);
    // top material feeds B PRE PF SN
    final heads=['B','PRE','PF','SN']; for(int i=0;i<4;i++){final x=758+i*104; rect(canvas,x,22,68,42,i==0?purple:const Color(0xff4b1a22),stroke:border,sw:3); txt(canvas,heads[i],x+13,23,27,color:pale,bold:true); rect(canvas,x-5,87,88,28,pink,stroke:border,sw:3); for(int j=0;j<3;j++) line(canvas,x+4+j*23,91,x+20+j*23,111,color:purple,sw:2); valve(canvas,x+58,101);}
    label(canvas,'▽',650,85,51,30,fs:21); label(canvas,'0%',700,85,68,30,fs:20);
    bigSilo(canvas);
    // upper weighing and dosing panels
    panel(canvas,720,180,278,148,fill:purple);
    panel(canvas,24,456,268,145,fill:pink);
    panel(canvas,325,418,208,146,fill:purple);
    panel(canvas,565,418,276,185,fill:blue);
    txt(canvas,'eau prédosée',592,566,21,color:pale,bold:true); label(canvas,'H2O-1',820,375,70,30,fill:const Color(0xff15e7ff),fs:19);
    // pipe network: from silo / dosing stations down to mixer
    line(canvas,302,428,300,786); line(canvas,224,754,224,787); line(canvas,556,749,556,787); line(canvas,862,735,862,787); line(canvas,224,787,862,787); line(canvas,300,787,300,900); line(canvas,556,787,556,900); line(canvas,862,787,862,815); line(canvas,300,815,300,900);
    rect(canvas,314,832,25,17,const Color(0xffb6c7b5),stroke:border,sw:2); valve(canvas,858,540,vertical:true); label(canvas,'0',885,528,59,40,fs:25);
    // three hoppers lower middle
    hopper(canvas,116,619,207,130,'1B101',pink,value:'0 kg'); hopper(canvas,488,620,134,138,'1B120',const Color(0xffe66ab6)); hopper(canvas,776,620,171,117,'1B103',const Color(0xff67a9ef));
    // top right cluster 1B102 and 1H120
    hopper(canvas,1010,181,174,105,'1B102',const Color(0xffe783ce));
    rect(canvas,1034,332,135,85,const Color(0xffe77acb),stroke:border,sw:4,radius:22); txt(canvas,'1H120',1062,337,22,color:pale,bold:true); rect(canvas,1054,376,96,27,pale,stroke:border,sw:2); txt(canvas,'0.0kg',1078,376,20,bold:true); valve(canvas,1016,312,vertical:true); rect(canvas,1122,286,57,39,green,stroke:border,sw:3); txt(canvas,'△',1133,282,34,color:pale,bold:true);
    // manifold pipes and valves
    line(canvas,1047,415,1002,455,color:pale,sw:8); line(canvas,1002,455,1186,455,color:pale,sw:8); valve(canvas,1020,455); valve(canvas,1120,455); valve(canvas,1170,455); line(canvas,1100,286,1100,330,color:pale,sw:8);
    // right pressure panel
    rect(canvas,1028,500,164,265,purple,stroke:pale,sw:4); label(canvas,'M',1041,511,52,42,fill:yellow,fs:26); rect(canvas,1041,558,52,42,pink,stroke:border,sw:3); txt(canvas,'▽',1048,557,31); label(canvas,'0',1041,606,52,39,fs:26); rect(canvas,1041,652,52,40,pink,stroke:border,sw:3); rect(canvas,1103,512,75,102,pink,stroke:border,sw:3); txt(canvas,'▽',1122,528,35); txt(canvas,'0',1145,583,22); rect(canvas,1040,700,140,28,pale,stroke:border,sw:2); txt(canvas,'0.10 bar',1087,700,20,bold:true); rect(canvas,1040,730,140,26,pale,stroke:border,sw:2); txt(canvas,'>>>> bar',1084,728,19,bold:true);
    // small percentage and flow indicators
    label(canvas,'▽  4%',882,744,124,30,fs:20); label(canvas,'2.71 %',382,837,145,33,fs:22);
    // mixer and its operator control panel
    mixer(canvas); lowerPanel(canvas);
    // bottom equipment 1E201, A301 and air pressure panel
    rect(canvas,245,1118,184,121,pink,stroke:border,sw:4); txt(canvas,'1E201',251,1121,22,color:pale,bold:true); label(canvas,'Q',365,1125,52,39,fs:25); rect(canvas,274,1181,127,31,pale,stroke:border,sw:3); txt(canvas,'0 kg',348,1180,21,bold:true);
    line(canvas,235,1247,658,1247,color:pink,sw:14); line(canvas,235,1247,658,1247,color:border,sw:3); valve(canvas,459,1247);
    rect(canvas,550,1140,56,106,const Color(0xff00621c),stroke:border,sw:4); p.color=pale;canvas.drawCircle(const Offset(579,1165),12,p); txt(canvas,'A301',547,1116,21,color:pale,bold:true); label(canvas,'P',651,1107,40,32,fill:const Color(0xffeaffee),fs:23);
    label(canvas,'41.4%',630,1150,84,34,fs:22); label(canvas,'M',723,1140,56,39,fill:yellow,fs:26); label(canvas,'2.40 N/cm²',630,1188,142,33,fs:19);
    rect(canvas,787,1146,65,67,pink,stroke:border,sw:3); txt(canvas,'◈ ◈',793,1155,20,color:purple,bold:true); txt(canvas,'◈',812,1182,20,color:purple,bold:true);
    // connectors and equipment tags
    line(canvas,620,1138,646,1138,color:pale,sw:3); line(canvas,606,1194,620,1194,color:pale,sw:3); label(canvas,'0A',49,952,76,30,fs:20);
    // touch zones visualization
    if(showTouchZones){ for(final e in hotspots.entries){p..color=Colors.cyan.withOpacity(.20)..style=PaintingStyle.fill;canvas.drawRect(e.value,p);p..color=Colors.cyan..style=PaintingStyle.stroke..strokeWidth=2;canvas.drawRect(e.value,p);p.style=PaintingStyle.fill;txt(canvas,e.key,e.value.left+3,e.value.top+3,12,color:Colors.white,bold:true);} }
    // active state indicator
    if(states.isNotEmpty){rect(canvas,8,1215,210,38,const Color(0xff092c18),stroke:Colors.white,sw:1);txt(canvas,'SELECT: ${states.keys.last}',15,1222,16,color:Colors.white,bold:true);}
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant MixerPainter oldDelegate) => oldDelegate.showTouchZones != showTouchZones || oldDelegate.states != states;
}

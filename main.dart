
import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main()=>runApp(const App());
class App extends StatelessWidget{
 const App({super.key});
 @override Widget build(BuildContext c)=>MaterialApp(title:'كفّ عن التدخين',debugShowCheckedModeBanner:false,theme:ThemeData(colorSchemeSeed:const Color(0xff287c67),useMaterial3:true),darkTheme:ThemeData(colorSchemeSeed:const Color(0xff287c67),brightness:Brightness.dark,useMaterial3:true),home:const Home());
}
class Home extends StatefulWidget{const Home({super.key});@override State<Home> createState()=>_HomeState();}
class _HomeState extends State<Home>{
 List<Map<String,dynamic>> logs=[]; int goal=30,tab=0; bool ready=false; Timer? timer;
 final reasons=['القهوة','بعد الطعام','التوتر','الملل','الرغبة في التدخين','وجود مدخنين','العادة','سبب آخر'];
 @override void initState(){super.initState();load();timer=Timer.periodic(const Duration(seconds:1),(_){if(mounted)setState((){});});}
 @override void dispose(){timer?.cancel();super.dispose();}
 Future<void> load()async{final p=await SharedPreferences.getInstance();logs=(p.getStringList('logs')??[]).map((s)=>Map<String,dynamic>.from(jsonDecode(s))).toList();goal=p.getInt('goal')??30;setState(()=>ready=true);}
 Future<void> save()async{final p=await SharedPreferences.getInstance();await p.setStringList('logs',logs.map(jsonEncode).toList());await p.setInt('goal',goal);if(mounted)setState((){});}
 String duration(Duration d){final n=d.inSeconds;return '${(n~/3600).toString().padLeft(2,'0')}:${((n%3600)~/60).toString().padLeft(2,'0')}:${(n%60).toString().padLeft(2,'0')}';}
 DateTime dt(Map m)=>DateTime.parse(m['time']);
 bool today(DateTime d){final n=DateTime.now();return d.year==n.year&&d.month==n.month&&d.day==n.day;}
 Future<void> add()async{DateTime time=DateTime.now();String? reason;final note=TextEditingController();final result=await showDialog<Map<String,dynamic>>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,update)=>AlertDialog(title:const Text('تسجيل سيجارة'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
 ListTile(title:const Text('التاريخ والوقت'),subtitle:Text(time.toString().substring(0,16)),onTap:()async{final d=await showDatePicker(context:ctx,initialDate:time,firstDate:DateTime(2020),lastDate:DateTime.now());if(d==null)return;if(!ctx.mounted)return;final t=await showTimePicker(context:ctx,initialTime:TimeOfDay.fromDateTime(time));if(t!=null)update(()=>time=DateTime(d.year,d.month,d.day,t.hour,t.minute));}),
 DropdownButtonFormField<String>(value:reason,decoration:const InputDecoration(labelText:'سبب التدخين'),items:reasons.map((r)=>DropdownMenuItem(value:r,child:Text(r))).toList(),onChanged:(v)=>update(()=>reason=v)),
 TextField(controller:note,decoration:const InputDecoration(labelText:'ملاحظة اختيارية'))])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(ctx,{'time':time.toIso8601String(),'reason':reason??'غير محدد','note':note.text}),child:const Text('حفظ'))])));
 if(result!=null){logs.add(result);logs.sort((a,b)=>dt(b).compareTo(dt(a)));await save();}}
 @override Widget build(BuildContext context){final now=DateTime.now();final elapsed=logs.isEmpty?Duration.zero:now.difference(dt(logs.first));final count=logs.where((m)=>today(dt(m))).length;
 return Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('كفّ عن التدخين')),body:!ready?const Center(child:CircularProgressIndicator()):tab==0?ListView(padding:const EdgeInsets.all(24),children:[
 const SizedBox(height:24),const Icon(Icons.timer_outlined,size:55,color:Color(0xff287c67)),const SizedBox(height:16),Center(child:Text(logs.isEmpty?'--:--:--':duration(elapsed),style:Theme.of(context).textTheme.displayMedium)),const Center(child:Text('منذ آخر سيجارة')),const SizedBox(height:28),
 Row(mainAxisAlignment:MainAxisAlignment.spaceEvenly,children:[Column(children:[Text('$count',style:Theme.of(context).textTheme.headlineMedium),const Text('سجائر اليوم')]),Column(children:[Text('$goal د',style:Theme.of(context).textTheme.headlineMedium),const Text('هدف الانتظار')])]),const SizedBox(height:30),
 FilledButton.icon(onPressed:add,icon:const Icon(Icons.add),label:const Padding(padding:EdgeInsets.all(16),child:Text('تسجيل سيجارة'))),
 const SizedBox(height:24),Text(logs.isNotEmpty&&elapsed.inMinutes>=goal?'بلغت المدة التي حددتها. القرار لك.':'أنت من يقرر، وأنت من يتحكم.',textAlign:TextAlign.center)
 ]):tab==1?ListView.builder(itemCount:logs.length,itemBuilder:(c,i){final m=logs[i];final gap=i+1<logs.length?dt(m).difference(dt(logs[i+1])).inMinutes:null;return ListTile(title:Text(m['reason']),subtitle:Text('${dt(m).toString().substring(0,16)}${gap==null?'':' • بعد $gap دقيقة'}\\n${m['note']}',maxLines:3),trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()async{final ok=await showDialog<bool>(context:c,builder:(x)=>AlertDialog(title:const Text('حذف التسجيل؟'),actions:[TextButton(onPressed:()=>Navigator.pop(x,false),child:const Text('إلغاء')),TextButton(onPressed:()=>Navigator.pop(x,true),child:const Text('حذف'))]));if(ok==true){logs.removeAt(i);await save();}}));}):tab==2?ListView(padding:const EdgeInsets.all(24),children:[Text('الإحصائيات',style:Theme.of(context).textTheme.headlineMedium),const SizedBox(height:24),for(int i=6;i>=0;i--)ListTile(title:Text(now.subtract(Duration(days:i)).toString().substring(0,10)),trailing:Text('${logs.where((m){final d=now.subtract(Duration(days:i));final t=dt(m);return d.year==t.year&&d.month==t.month&&d.day==t.day;}).length} سيجارة')),ListTile(title:const Text('متوسط الفاصل بين السجائر'),trailing:Text(logs.length<2?'—':'${dt(logs.first).difference(dt(logs.last)).inMinutes~/(logs.length-1)} دقيقة'))]):ListView(padding:const EdgeInsets.all(24),children:[const Text('المدة المستهدفة بين السجائر'),Slider(value:goal.toDouble(),min:1,max:180,divisions:179,label:'$goal دقيقة',onChanged:(v){setState(()=>goal=v.round());},onChangeEnd:(_)=>save()),Center(child:Text('$goal دقيقة')),const SizedBox(height:24),const Text('التطبيق لا يمنعك من التدخين ولا يفرض عليك أهدافًا. يمكنك تغيير هدفك في أي وقت.')]),
 bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const [NavigationDestination(icon:Icon(Icons.home_outlined),label:'الرئيسية'),NavigationDestination(icon:Icon(Icons.list),label:'السجل'),NavigationDestination(icon:Icon(Icons.bar_chart),label:'الإحصائيات'),NavigationDestination(icon:Icon(Icons.settings_outlined),label:'الإعدادات')])));
 }
}

import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const green = Color(0xFF168568);
const ink = Color(0xFF1D1C1A);
const paper = Color(0xFFFAF9F6);

void main() => runApp(const ApkAgentApp());

class ApkAgentApp extends StatelessWidget {
  const ApkAgentApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'APK Agent',
    theme: ThemeData(
      useMaterial3: true, scaffoldBackgroundColor: paper,
      colorScheme: ColorScheme.fromSeed(seedColor: green),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(backgroundColor: paper, foregroundColor: ink, elevation: 0),
    ),
    home: const HomePage(),
  );
}

class ApiConfig {
  String url, key, model;
  ApiConfig({this.url='https://api.openai.com/v1', this.key='', this.model='gpt-4o-mini'});
  static Future<ApiConfig> load() async {
    final p = await SharedPreferences.getInstance();
    return ApiConfig(
      url:p.getString('api_url') ?? 'https://api.openai.com/v1',
      key:p.getString('api_key') ?? '',
      model:p.getString('api_model') ?? 'gpt-4o-mini',
    );
  }
  Future<void> save() async {
    final p=await SharedPreferences.getInstance();
    await p.setString('api_url',url.trim());
    await p.setString('api_key',key.trim());
    await p.setString('api_model',model.trim());
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState()=>_HomePageState();
}
class _HomePageState extends State<HomePage> {
  String? selectedFile;
  Future<void> pickApk() async {
    final result=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['apk']);
    if(result!=null && mounted) setState(()=>selectedFile=result.files.single.name);
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(
      title:const Text('APK Agent',style:TextStyle(fontSize:23,fontWeight:FontWeight.bold)),
      actions:[IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const SettingsPage())),icon:const Icon(Icons.settings,size:28))],
    ),
    body:SafeArea(child:SingleChildScrollView(padding:const EdgeInsets.fromLTRB(22,28,22,30),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      const SizedBox(height:12),
      const Text('ماذا نطوّر اليوم؟',textAlign:TextAlign.right,style:TextStyle(fontSize:32,fontWeight:FontWeight.w800,color:ink)),
      const SizedBox(height:10),
      const Text('تحدث مع مساعدك الذكي واكتب ما تريد بكلماتك العادية.',textAlign:TextAlign.right,style:TextStyle(fontSize:17,color:Colors.black54)),
      const SizedBox(height:34),
      FilledButton.icon(onPressed:pickApk,icon:const Icon(Icons.add,size:30),label:const Text('اختر ملف APK',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),style:FilledButton.styleFrom(backgroundColor:ink,foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(vertical:22),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(25)))),
      if(selectedFile!=null) Padding(padding:const EdgeInsets.only(top:10),child:Text('الملف المحدد: $selectedFile',textAlign:TextAlign.right,style:const TextStyle(color:green))),
      const SizedBox(height:18),
      InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const TeamPage())),borderRadius:BorderRadius.circular(24),child:Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:Colors.white,border:Border.all(color:const Color(0xFFE8E5DF)),borderRadius:BorderRadius.circular(24)),child:const Row(children:[
        Icon(Icons.smart_toy,color:green,size:42),SizedBox(width:15),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.end,children:[Text('فريقك ومهاراته',style:TextStyle(fontSize:21,fontWeight:FontWeight.bold)),Text('المساعد والباحث والمراجع والمبرمج',style:TextStyle(color:Colors.black54,fontSize:14))])),Icon(Icons.arrow_forward_ios,size:17)
      ]))),
      const SizedBox(height:36),
      const Text('ابدأ محادثة جديدة',textAlign:TextAlign.right,style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
      const SizedBox(height:14),
      FilledButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ChatPage())),style:FilledButton.styleFrom(backgroundColor:green,padding:const EdgeInsets.symmetric(vertical:18),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18))),child:const Text('افتح الشات',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold))),
      const SizedBox(height:12),
      const Text('يدعم مفاتيح API لمزوّدي الخدمات المتوافقين مع واجهة OpenAI Chat Completions. أدخل رابط الخدمة واسم النموذج من الإعدادات.',textAlign:TextAlign.right,style:TextStyle(color:Colors.black54,height:1.6)),
    ]))),
  );
}

class TeamPage extends StatelessWidget {
 const TeamPage({super.key});
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('فريقك ومهاراته',style:TextStyle(fontWeight:FontWeight.bold))),body:GridView.count(padding:const EdgeInsets.all(18),crossAxisCount:2,crossAxisSpacing:12,mainAxisSpacing:12,childAspectRatio:.92,children:const [
  TeamCard(icon:Icons.chat_bubble_outline,title:'المساعد',desc:'يفهم طلبك وينظم العمل',color:green),
  TeamCard(icon:Icons.search,title:'الباحث',desc:'يساعدك في البحث والتحليل',color:Colors.blue),
  TeamCard(icon:Icons.verified_user_outlined,title:'المراجع',desc:'يراجع الإجابات ويكشف الأخطاء',color:Colors.deepPurple),
  TeamCard(icon:Icons.code,title:'المبرمج',desc:'يساعدك في كتابة الكود',color:Colors.orange),
 ]));
}
class TeamCard extends StatelessWidget {
 final IconData icon; final String title,desc; final Color color;
 const TeamCard({super.key,required this.icon,required this.title,required this.desc,required this.color});
 @override Widget build(BuildContext context)=>Container(decoration:BoxDecoration(color:Colors.white,border:Border.all(color:const Color(0xFFE8E5DF)),borderRadius:BorderRadius.circular(22)),padding:const EdgeInsets.all(16),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[CircleAvatar(radius:31,backgroundColor:color.withOpacity(.12),child:Icon(icon,color:color,size:32)),const SizedBox(height:14),Text(title,style:const TextStyle(fontSize:19,fontWeight:FontWeight.bold)),const SizedBox(height:7),Text(desc,textAlign:TextAlign.center,style:const TextStyle(color:Colors.black54))]));
}

class SettingsPage extends StatefulWidget { const SettingsPage({super.key}); @override State<SettingsPage> createState()=>_SettingsPageState(); }
class _SettingsPageState extends State<SettingsPage> {
 final url=TextEditingController(),key=TextEditingController(),model=TextEditingController();
 bool obscure=true,loading=true;
 @override void initState(){super.initState();ApiConfig.load().then((c){if(!mounted)return;url.text=c.url;key.text=c.key;model.text=c.model;setState(()=>loading=false);});}
 @override void dispose(){url.dispose();key.dispose();model.dispose();super.dispose();}
 Future<void> save() async {if(url.text.trim().isEmpty||model.text.trim().isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('أدخل رابط API واسم النموذج')));return;}final c=ApiConfig(url:url.text,key:key.text,model:model.text);await c.save();if(mounted){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم حفظ الإعدادات')));Navigator.pop(context);}}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('إعدادات API')),body:loading?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(22),children:[
  const Text('إعداد مزوّد الذكاء الاصطناعي',textAlign:TextAlign.right,style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
  const SizedBox(height:8),const Text('يمكنك استخدام أي مزوّد يوفّر واجهة متوافقة مع OpenAI Chat Completions.',textAlign:TextAlign.right,style:TextStyle(color:Colors.black54,height:1.5)),
  const SizedBox(height:24),const Text('رابط API الأساسي',textAlign:TextAlign.right),const SizedBox(height:7),TextField(controller:url,textDirection:TextDirection.ltr,decoration:const InputDecoration(hintText:'https://api.openai.com/v1',border:OutlineInputBorder())),
  const SizedBox(height:18),const Text('مفتاح API',textAlign:TextAlign.right),const SizedBox(height:7),TextField(controller:key,obscureText:obscure,textDirection:TextDirection.ltr,decoration:InputDecoration(border:const OutlineInputBorder(),suffixIcon:IconButton(icon:Icon(obscure?Icons.visibility:Icons.visibility_off),onPressed:()=>setState(()=>obscure=!obscure)))),
  const SizedBox(height:18),const Text('اسم النموذج (Model)',textAlign:TextAlign.right),const SizedBox(height:7),TextField(controller:model,textDirection:TextDirection.ltr,decoration:const InputDecoration(hintText:'gpt-4o-mini',border:OutlineInputBorder())),
  const SizedBox(height:25),FilledButton(onPressed:save,style:FilledButton.styleFrom(backgroundColor:green,padding:const EdgeInsets.all(16)),child:const Text('حفظ الإعدادات')),
 ]));
}

class ChatMessage { final String text; final bool user; ChatMessage(this.text,this.user); }
class ChatPage extends StatefulWidget { const ChatPage({super.key}); @override State<ChatPage> createState()=>_ChatPageState(); }
class _ChatPageState extends State<ChatPage> {
 final input=TextEditingController(); final scroll=ScrollController(); final messages=<ChatMessage>[];
 bool busy=false; String modelName='...';
 @override void initState(){super.initState();ApiConfig.load().then((c){if(mounted)setState(()=>modelName=c.model);});}
 @override void dispose(){input.dispose();scroll.dispose();super.dispose();}
 Future<void> send() async {
  final prompt=input.text.trim(); if(prompt.isEmpty||busy)return;
  final cfg=await ApiConfig.load();
  if(cfg.key.isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('أضف مفتاح API من الإعدادات أولاً')));return;}
  setState((){messages.add(ChatMessage(prompt,true));input.clear();busy=true;});
  _toBottom();
  try {
   final base=cfg.url.trim().replaceAll(RegExp(r'/+$'),'');
   final uri=Uri.parse('$base/chat/completions');
   final history=messages.map((m)=>{'role':m.user?'user':'assistant','content':m.text}).toList();
   final response=await http.post(uri,headers:{'Content-Type':'application/json','Authorization':'Bearer ${cfg.key}'},body:jsonEncode({'model':cfg.model,'messages':history,'stream':false})).timeout(const Duration(seconds:90));
   if(response.statusCode<200||response.statusCode>=300){
    String detail='HTTP ${response.statusCode}';
    try{final j=jsonDecode(response.body);detail=j['error']?['message']?.toString()??detail;}catch(_){}
    throw Exception(detail);
   }
   final data=jsonDecode(utf8.decode(response.bodyBytes));
   final answer=data['choices']?[0]?['message']?['content']?.toString();
   if(answer==null||answer.trim().isEmpty)throw Exception('لم يصل رد نصي من النموذج');
   if(mounted)setState(()=>messages.add(ChatMessage(answer,false)));
  } catch(e) {
   if(mounted)setState(()=>messages.add(ChatMessage('تعذّر الاتصال: ${e.toString().replaceFirst('Exception: ','')}\nتحقق من رابط API والمفتاح واسم النموذج والإنترنت.',false)));
  } finally {if(mounted){setState(()=>busy=false);_toBottom();}}
 }
 void _toBottom(){WidgetsBinding.instance.addPostFrameCallback((_){if(scroll.hasClients)scroll.animateTo(scroll.position.maxScrollExtent,duration:const Duration(milliseconds:250),curve:Curves.easeOut);});}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Column(crossAxisAlignment:CrossAxisAlignment.end,children:[const Text('المحادثة',style:TextStyle(fontWeight:FontWeight.bold,fontSize:22)),Text(modelName,style:const TextStyle(fontSize:12,color:Colors.black54))]),actions:[IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const SettingsPage())),icon:const Icon(Icons.tune))]),body:SafeArea(child:Column(children:[
  Expanded(child:messages.isEmpty?const Center(child:Padding(padding:EdgeInsets.all(35),child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.smart_toy_outlined,size:65,color:green),SizedBox(height:15),Text('أهلاً بك! كيف أساعدك؟',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),SizedBox(height:8),Text('اكتب رسالتك لبدء المحادثة مع النموذج الذي اخترته.',textAlign:TextAlign.center,style:TextStyle(color:Colors.black54))]))):ListView.builder(controller:scroll,padding:const EdgeInsets.all(16),itemCount:messages.length+(busy?1:0),itemBuilder:(context,i){if(i==messages.length)return const Align(alignment:Alignment.centerLeft,child:Padding(padding:EdgeInsets.all(14),child:SizedBox(width:20,height:20,child:CircularProgressIndicator(strokeWidth:2))));final m=messages[i];return Align(alignment:m.user?Alignment.centerRight:Alignment.centerLeft,child:Container(margin:const EdgeInsets.symmetric(vertical:7),padding:const EdgeInsets.all(15),constraints:BoxConstraints(maxWidth:MediaQuery.of(context).size.width*.86),decoration:BoxDecoration(color:m.user?const Color(0xFFF0EDE6):const Color(0xFFFCEBE9),borderRadius:BorderRadius.circular(22)),child:SelectableText(m.text,textDirection:TextDirection.rtl,style:TextStyle(fontSize:16,height:1.55,color:m.user?ink:const Color(0xFF8C3434)))));})),
  Container(padding:const EdgeInsets.fromLTRB(12,9,12,12),decoration:const BoxDecoration(color:Colors.white,border:Border(top:BorderSide(color:Color(0xFFE8E5DF)))),child:Row(crossAxisAlignment:CrossAxisAlignment.end,children:[
   IconButton(onPressed:busy?null:send,icon:const Icon(Icons.arrow_upward),style:IconButton.styleFrom(backgroundColor:green,foregroundColor:Colors.white,fixedSize:const Size(48,48))),
   const SizedBox(width:8),Expanded(child:TextField(controller:input,minLines:1,maxLines:5,textDirection:TextDirection.rtl,onSubmitted:(_)=>send(),decoration:InputDecoration(hintText:'اكتب ما تريده...',filled:true,fillColor:paper,border:OutlineInputBorder(borderRadius:BorderRadius.circular(22),borderSide:BorderSide.none),contentPadding:const EdgeInsets.symmetric(horizontal:18,vertical:15)))),
  ]))
 ])));
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

String excelUrl =
    "https://docs.google.com/spreadsheets/d/1mFNVkxB-lYY7QJJFq7hFTzx7Wz0-snro0-HWlmnb2DM/edit?usp=sharing";

class FormUrl {
  String? name;
  int? systolic;
  int? diastolic;
  double? weight;
  int? pulse;
  double? sugar;

  FormUrl(
      {required this.name,
        required this.systolic,
        required this.diastolic,
        required this.pulse,
        required this.sugar,
        required this.weight
      });

  String getFormUrl() {
    String prefix = "https://docs.google.com/forms/d/e/1FAIpQLScCKlxsqqXwDewmBdJ6v8wNU4qyy3CmtFG65aGfOtfGhlx47A/formResponse?&submit=Submit?usp=pp_url&";
    List<String> param = [];
    if(name!=null){
      param.add("entry.1502245942=${name}");
    }
    if(systolic!=null) {
      param.add("entry.633685226=${systolic}");
    }
    if(diastolic!=null) {
      param.add("entry.1231069252=${diastolic}");
    }
    if(weight!=null) {
      param.add("entry.2128117388=${weight}");
    }
    if(pulse!=null) {
      param.add("entry.578396317=${pulse}");
    }
    if(sugar!=null){
      param.add("entry.397085539=${sugar}");
    }

    return prefix + param.join("&");
  }
}


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Medi Journal',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  void dispose(){
    nameController.dispose();
    systolicController.dispose();
    diastolicController.dispose();
    pulseController.dispose();
    sugarController.dispose();
    weightController.dispose();
    super.dispose();
  }

  void _getRequest(FormUrl formUrl) async {
      final response = await http.get(Uri.parse(formUrl.getFormUrl()));
  }

  Widget dataCard({required String title, required List<Widget> childrenList}) {
    childrenList.insert(
        0,
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
        ));
    return Container(
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.purple[200],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: childrenList,
      ),
    );
  }

  showAlertDialog({required BuildContext context,required String title, required String body}) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              child: const Text("OK"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void validateName(){
    if(nameController.text.isEmpty){
      showAlertDialog(context: context, title: "Name cannot be empty", body: "The name field is empty. Please enter a valid name.");
      clearControllers();
    }
  }

  void clearControllers(){
    systolicController.clear();
    diastolicController.clear();
    pulseController.clear();
    sugarController.clear();
    weightController.clear();
  }

  void submitForm() {
    validateName();

    _getRequest(FormUrl(
        name: nameController.text.trim(),
        systolic: int.tryParse(systolicController.text.trim()),
        diastolic: int.tryParse(diastolicController.text.trim()),
        pulse: int.tryParse(pulseController.text.trim()),
        sugar: double.tryParse(sugarController.text.trim()),
        weight: double.tryParse(weightController.text.trim())
    ));

    clearControllers();
  }

  final nameController = TextEditingController();
  final systolicController = TextEditingController();
  final diastolicController = TextEditingController();
  final weightController = TextEditingController();
  final pulseController = TextEditingController();
  final sugarController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Record",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.purple,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.info,
              color: Colors.white,
            ),
            onPressed: () {
              Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const InfoPage()));
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              // padding: EdgeInsets.all(10),
              child: TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Name",
                ),
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.name,
              ),
            ),
            dataCard(title: "Blood Pressure", childrenList: [
              TextField(
                controller: systolicController,
                decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: "Systolic pressure"),
                textInputAction: TextInputAction.next,
                keyboardType: const TextInputType.numberWithOptions(
                    decimal: false, signed: false),
              ),
              const SizedBox(
                height: 5,
              ),
              TextField(
                controller: diastolicController,
                decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: "Diastolic pressure"),
                textInputAction: TextInputAction.next,
                keyboardType: const TextInputType.numberWithOptions(
                    decimal: false, signed: false),
              ),
              const SizedBox(
                height: 5,
              ),
              TextField(
                controller: pulseController,
                decoration: const InputDecoration(
                    border: OutlineInputBorder(), hintText: "Pulse"),
                textInputAction: TextInputAction.done,
                keyboardType: const TextInputType.numberWithOptions(
                    decimal: false, signed: false),
              ),
              const SizedBox(
                height: 5,
              ),
              SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: submitForm,
                    child: const Text("SUBMIT"),
                  ))
            ]),
            dataCard(title: "Blood Sugar", childrenList: [
              TextField(
                controller: sugarController,
                decoration: const InputDecoration(
                    border: OutlineInputBorder(), hintText: "sugar"),
                textInputAction: TextInputAction.done,
                keyboardType: const TextInputType.numberWithOptions(
                    decimal: true, signed: false),
              ),
              const SizedBox(
                height: 5,
              ),
              SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: submitForm,
                    child: const Text("SUBMIT"),
                  ))
            ]),
            dataCard(title: "Weight", childrenList: [
              TextField(
                controller: weightController,
                decoration: const InputDecoration(
                    border: OutlineInputBorder(), hintText: "Weight"),
                textInputAction: TextInputAction.done,
                keyboardType: const TextInputType.numberWithOptions(
                    decimal: true, signed: false),
              ),
              const SizedBox(
                height: 5,
              ),
              SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: submitForm,
                    child: const Text("SUBMIT"),
                  ))
            ]),
          ],
        ),
      ),
    );
  }
}

class InfoPage extends StatelessWidget {
  const InfoPage({super.key});

  Widget dataCard({required String title, required List<Widget> childrenList}){
    childrenList.insert(0, Text(title,style: const TextStyle(fontWeight: FontWeight.bold,fontSize: 25),));
    return Container(
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.purple[300],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: childrenList,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Information",style: TextStyle(color: Colors.white),),
        backgroundColor: Colors.purple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            dataCard(
                title:"Form Data",
                childrenList:[
                  const Text("For accessing the submitted data in excel format use the following link"),
                  Text(excelUrl,style: const TextStyle(color: Colors.deepPurple,decoration: TextDecoration.underline),),
                  SizedBox(width: double.infinity,child: ElevatedButton(onPressed: (){
                    Clipboard.setData(ClipboardData(text: excelUrl)).then((_){
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Link copied to clipboard")));
                    });
                  }, child: const Text("COPY LINK")))
                ]
            ),
            dataCard(
                title: "Developer",
                childrenList: [
                  const Text("Name: Shreyanshu Shubham"),
                  const Text("For any request or complains contact any of the developers mentioned above"),
                ])
          ],
        ),
      ),
    );
  }
}

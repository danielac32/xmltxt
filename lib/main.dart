import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:xmltxt2/views/child/home.dart';
import 'package:xmltxt2/views/model/file_info.dart';
import 'package:xmltxt2/views/model/list_dir_response.dart';
import 'package:xmltxt2/views/model/list_process_response.dart';
import 'package:xmltxt2/views/service/xml_service.dart';

import 'core/constant/constant.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config=await ConfigLoader.loadConfig();
  //print(config['api_url']);
  AppStrings.urlApi=config['api_url'];
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'SIGECOF - SENIAT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0061A4)),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home:  SENIATUploadView(),
    );
  }
}

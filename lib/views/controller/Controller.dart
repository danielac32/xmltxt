import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../model/file_info.dart';
import '../model/list_dir_response.dart';
import '../model/list_process_response.dart';
import '../service/xml_service.dart';
import 'package:file_picker/file_picker.dart';



class SeniatController extends GetxController {
  // Estados
  var xmlFiles = <FileInfo>[].obs; // Ahora contiene FileInfo directamente
  var resultados = <Map<String, dynamic>>[].obs;
  var totalPlanillas = 0.obs;
  var totalErrores = 0.obs;
  var isLoading = false.obs;
  var isProcessing = false.obs;

  Future<void> consultarArchivos() async {
    isLoading.value = true;
    xmlFiles.clear();
    resultados.clear();

    //await Future.delayed(const Duration(seconds: 2));
    final apiResponse = await XmlService.get('api/xmltxt/list');
    if (apiResponse == null || apiResponse.isEmpty) {
      Get.snackbar('Información', 'No se encontraron archivos');
      xmlFiles.clear();
      isLoading.value = false;
      return;
    }
    final res = ListDir.fromJson(apiResponse);
    if (res.res == null || res.res!.files == null || res.res!.files!.isEmpty) {
      Get.snackbar('Información', 'No hay archivos disponibles');
      xmlFiles.clear();
      isLoading.value = false;
      return;
    }

    final processedFiles = res.res!.files!.map((str) {
      final fileInfo = FileInfo.fromString(str);
      debugPrint('Procesado: ${fileInfo.name} | ${fileInfo.date} | ${fileInfo.size}');
      return fileInfo;
    }).toList();

    xmlFiles.assignAll(processedFiles);
    isLoading.value = false;
  }


  Future<void> deleteFile(int index) async {
    //resultados.removeWhere((file)=>)
    if (index < 0 || index >= xmlFiles.length) {
      Get.snackbar("Error", "Índice inválido para eliminar: $index");
      return;
    }
    xmlFiles.removeAt(index);
    Get.snackbar(
      "Eliminado",
      "Archivo eliminado correctamente.",
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  Future<void> subirArchivo() async {
    try {
      // Abrir selector de archivos
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xml'], // Solo permitir .xml
        allowMultiple: true,
      );

      if (result == null || result.files.isEmpty) {
        // Usuario canceló
        return;
      }

      final file = result.files.first;

      // Mostrar carga
      isLoading.value = true;
      update(); // Forzar actualización del botón
      // Aquí usas XmlService para subir el archivo
      // Suponiendo que tienes un método `uploadFile` que acepta `Uint8List` o `List<int>`

      final base64Image = base64Encode(file.bytes!);
      // Preparar cuerpo del request
      final body = {
        'file': {
          'filename': file.name,
          'content': base64Image,
        }
      };
      // Usamos el método postImage del MediaService
      final response = await XmlService.upload('api/xmltxt/upload', body: body);

      isLoading.value = false;

      if (response != null && response['success'] == true) {
        Get.snackbar("Éxito", "Archivo '${file.name}' subido correctamente.");
        // Opcional: vuelve a consultar los archivos para actualizar la lista
        await consultarArchivos();
      } else {
        Get.snackbar("Error", "Falló la subida: ${response?['message'] ?? 'Desconocido'}");
      }
    } catch (e) {
      isLoading.value = false;
      Get.snackbar("Error", "No se pudo subir el archivo: $e");
      debugPrint("Error al subir archivo: $e");
    } finally {
      isLoading.value = false;
      update(); // Asegura que el botón vuelva al estado normal
    }
  }



  Future<void> procesarArchivos() async {
    if (xmlFiles.isEmpty) {
      Get.snackbar("Advertencia", "No hay archivos para procesar.");
      return;
    }

    isProcessing.value = true;

    try {
      final apiResponse = await XmlService.get('api/xmltxt/process');

      if (apiResponse == null || apiResponse.isEmpty) {
        Get.snackbar('Error', 'No se recibió respuesta del servidor');
        return;
      }

      final res = ListProcess.fromJson(apiResponse);

      // ✅ Convertimos los objetos Resultados a Map<String, dynamic>
      if (res.resultados != null && res.resultados!.isNotEmpty) {
        final List<Map<String, dynamic>> mappedResults = res.resultados!
            .map((resultado) => resultado.toJson())
            .toList();

        resultados.assignAll(mappedResults);
      } else {
        Get.snackbar("Información", "No se encontraron resultados");
      }

      totalPlanillas.value = res.totalPlanillas ?? 0;
      totalErrores.value = res.totalErrores ?? 0;

      Get.snackbar("Éxito", "Se procesaron ${resultados.length} archivos.");
    } catch (e) {
      Get.snackbar("Error", "Ocurrió un error al procesar: $e");
      debugPrint("Error al procesar archivos: $e");
    } finally {
      isProcessing.value = false;
    }
  }
}
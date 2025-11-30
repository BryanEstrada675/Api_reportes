import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Map<String, dynamic>> _reportes = [];

  Future<void> _agregarReporte() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);

    if (image == null) return;

    Uint8List? imageBytes;
    if (kIsWeb) {
      imageBytes = await image.readAsBytes();
    }

    TextEditingController nombreController = TextEditingController();
    TextEditingController ubicacionController = TextEditingController();
    TextEditingController descripcionController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Nuevo Reporte"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreController,
                decoration: const InputDecoration(labelText: "Nombre"),
              ),
              TextField(
                controller: ubicacionController,
                decoration: const InputDecoration(labelText: "Ubicación"),
              ),
              TextField(
                controller: descripcionController,
                decoration: const InputDecoration(labelText: "Descripción"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _reportes.add({
                  "nombre": nombreController.text.isEmpty
                      ? "Anónimo"
                      : nombreController.text,
                  "ubicacion": ubicacionController.text,
                  "descripcion": descripcionController.text,
                  "imagen": image.path,
                  "imagenBytes": imageBytes,
                  "tiempo": "Hace un momento",
                });
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3333FF),
              foregroundColor: Colors.white,
            ),
            child: const Text("Guardar"),
          ),
        ],
      ),
    );
  }

  void _verImagenCompleta(Map<String, dynamic> reporte) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black87,
        insetPadding: const EdgeInsets.all(10),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: InteractiveViewer(
            panEnabled: true,
            minScale: 0.5,
            maxScale: 4.0,
            child: kIsWeb
                ? Image.memory(
                    reporte["imagenBytes"],
                    fit: BoxFit.contain,
                  )
                : Image.file(
                    File(reporte["imagen"]),
                    fit: BoxFit.contain,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildReporteCard(Map<String, dynamic> reporte) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFF3333FF),
                  child: Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reporte["nombre"],
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Text(
                      reporte["ubicacion"].isEmpty
                          ? "Ubicación no especificada"
                          : reporte["ubicacion"],
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  reporte["tiempo"],
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (reporte["imagen"] != null)
              GestureDetector(
                onTap: () => _verImagenCompleta(reporte),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: kIsWeb
                      ? Image.memory(
                          reporte["imagenBytes"],
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        )
                      : Image.file(
                          File(reporte["imagen"]),
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                ),
              ),
            const SizedBox(height: 10),
            Text(
              reporte["descripcion"].isEmpty
                  ? "Sin descripción"
                  : reporte["descripcion"],
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: const [
                Icon(Icons.thumb_up_alt_outlined, color: Color.fromARGB(255, 0, 0, 0)),
                Icon(Icons.comment_outlined, color: Color.fromARGB(255, 0, 0, 0)),
                Icon(Icons.share_outlined, color: Color.fromARGB(255, 0, 0, 0)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reportes"),
        backgroundColor: const Color(0xFF3333FF),
        foregroundColor: Colors.white,
      ),
      body: _reportes.isEmpty
          ? const Center(
              child: Text(
                "No hay reportes aún.\nPresiona el botón para agregar uno.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: _reportes.length,
              itemBuilder: (context, index) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: _buildReporteCard(_reportes[index]),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _agregarReporte,
        backgroundColor: Colors.black, 
        foregroundColor: Colors.white, 
        label: const Text("Agregar"),
        icon: const Icon(Icons.add),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'db/database.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CRUD SQLite Flutter',
      theme: ThemeData(primarySwatch: Colors.indigo),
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
  final dbHelper = DatabaseHelper.instance;

  final TextEditingController nombreCtrl = TextEditingController();
  final TextEditingController categoriaCtrl = TextEditingController();
  final TextEditingController fechaCtrl = TextEditingController();

  List<Map<String, dynamic>> tareas = [];

  void _actualizarLista() async {
    final datos = await dbHelper.queryAllRows();
    setState(() {
      tareas = datos;
    });
  }

  @override
  void initState() {
    super.initState();
    _actualizarLista();
  }

  void _insertar() async {
    if (nombreCtrl.text.isEmpty || categoriaCtrl.text.isEmpty || fechaCtrl.text.isEmpty) return;
    await dbHelper.insert({
      'nombre': nombreCtrl.text,
      'categoria': categoriaCtrl.text,
      'fecha': fechaCtrl.text,
    });
    _limpiarCampos();
    _actualizarLista();
  }

  void _actualizar(int id) async {
    await dbHelper.update({
      'id': id,
      'nombre': nombreCtrl.text,
      'categoria': categoriaCtrl.text,
      'fecha': fechaCtrl.text,
    });
    _limpiarCampos();
    _actualizarLista();
  }

  void _eliminar(int id) async {
    await dbHelper.delete(id);
    _actualizarLista();
  }

  void _limpiarCampos() {
    nombreCtrl.clear();
    categoriaCtrl.clear();
    fechaCtrl.clear();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        fechaCtrl.text = "${picked.day.toString().padLeft(2,'0')}/${picked.month.toString().padLeft(2,'0')}/${picked.year}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("CRUD SQLite Básico")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: nombreCtrl, decoration: const InputDecoration(labelText: "Nombre")),
            TextField(controller: categoriaCtrl, decoration: const InputDecoration(labelText: "Categoría")),
            TextField(
              controller: fechaCtrl,
              decoration: const InputDecoration(labelText: "Fecha"),
              readOnly: true,
              onTap: () => _selectDate(context),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(onPressed: _insertar, child: const Text("Agregar")),
                ElevatedButton(onPressed: _limpiarCampos, child: const Text("Limpiar")),
              ],
            ),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: tareas.length,
                itemBuilder: (context, index) {
                  final item = tareas[index];
                  return ListTile(
                    title: Text("${item['nombre']}"),
                    subtitle: Text("Categoría: ${item['categoria']} | Fecha: ${item['fecha']}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () {
                            nombreCtrl.text = item['nombre'];
                            categoriaCtrl.text = item['categoria'];
                            fechaCtrl.text = item['fecha'];
                            _actualizar(item['id']);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _eliminar(item['id']),
                        ),
                      ],
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}

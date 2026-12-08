import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class Gasto {
  final DateTime mes;
  final double importe;

  Gasto({
    required this.mes,
    required this.importe,
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Control Gastos',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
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
  final List<Gasto> gastos = [];

  final List<String> nombresMes = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  List<DateTime> obtenerMeses() {
    final ahora = DateTime.now();

    return List.generate(
      200,
      (index) => DateTime(
        ahora.year,
        ahora.month - index,
      ),
    );
  }

  double totalMes(DateTime mes) {
    return gastos
        .where(
          (g) =>
              g.mes.year == mes.year &&
              g.mes.month == mes.month,
        )
        .fold(
          0,
          (total, gasto) => total + gasto.importe,
        );
  }

  Future<void> abrirDialogoNuevoGasto() async {
    final controller = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Nuevo gasto'),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            decoration: const InputDecoration(
              labelText: 'Importe',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final importe =
                    double.tryParse(controller.text);

                if (importe == null) return;

                final ahora = DateTime.now();

                setState(() {
                  gastos.add(
                    Gasto(
                      mes: DateTime(
                        ahora.year,
                        ahora.month,
                      ),
                      importe: importe,
                    ),
                  );
                });

                Navigator.pop(context);
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final meses = obtenerMeses();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis gastos'),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.2,
        ),
        itemCount: meses.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return InkWell(
              onTap: abrirDialogoNuevoGasto,
              child: Card(
                color: Colors.blue,
                child: const Center(
                  child: Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 50,
                  ),
                ),
              ),
            );
          }

          final mes = meses[index - 1];
          final total = totalMes(mes);

          return Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  Text(
                    nombresMes[mes.month - 1],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${mes.year}',
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${total.toStringAsFixed(2)} €',
                    style: const TextStyle(
                      fontSize: 22,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
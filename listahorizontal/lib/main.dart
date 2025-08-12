import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lista Horizontal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const FormularioPage(title: 'Lista Horizontal de Formulários'),
    );
  }
}

class FormularioPage extends StatefulWidget {
  const FormularioPage({super.key, required this.title});

  final String title;

  @override
  State<FormularioPage> createState() => _FormularioPageState();
}

class _FormularioPageState extends State<FormularioPage> {
  final PageController _pageController = PageController(viewportFraction: 0.35);
  final List<Formulario> _formularios = [];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _adicionarFormulario() {
    setState(() {
      _formularios.add(Formulario());
      // Após adicionar, rola para o novo formulário
      Future.delayed(const Duration(milliseconds: 100), () {
        _pageController.animateToPage(
          _formularios.length - 1,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Column(
        children: [
          Expanded(
            child: _formularios.isEmpty
                ? const Center(
                    child: Text(
                      'Adicione um formulário usando o botão abaixo',
                      style: TextStyle(fontSize: 16),
                    ),
                  )
                : PageView.builder(
                    controller: _pageController,
                    itemCount: _formularios.length,
                    itemBuilder: (context, index) {
                      return FormularioCard(
                        formulario: _formularios[index],
                        index: index,
                        onDelete: () {
                          setState(() {
                            _formularios.removeAt(index);
                          });
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _adicionarFormulario,
        tooltip: 'Adicionar Formulário',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class Formulario {
  String nomeCompleto = '';
  DateTime? dataNascimento;
  String sexo = '';
}

class FormularioCard extends StatefulWidget {
  final Formulario formulario;
  final int index;
  final VoidCallback onDelete;

  const FormularioCard({
    super.key,
    required this.formulario,
    required this.index,
    required this.onDelete,
  });

  @override
  State<FormularioCard> createState() => _FormularioCardState();
}

class _FormularioCardState extends State<FormularioCard> {
  final TextEditingController _dataController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.formulario.dataNascimento != null) {
      _dataController.text = _formatarData(widget.formulario.dataNascimento!);
    }
  }

  @override
  void dispose() {
    _dataController.dispose();
    super.dispose();
  }

  String _formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';
  }

  Future<void> _selecionarData(BuildContext context) async {
    final DateTime hoje = DateTime.now();
    final DateTime dataInicial = widget.formulario.dataNascimento ?? DateTime(hoje.year - 20, hoje.month, hoje.day);
    
    showDatePicker(
      context: context,
      initialDate: dataInicial,
      firstDate: DateTime(1900),
      lastDate: hoje,
    ).then((data) {
      if (data != null) {
        setState(() {
          widget.formulario.dataNascimento = data;
          _dataController.text = _formatarData(data);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
       margin: const EdgeInsets.all(5),
       elevation: 4,
       color: Colors.blue[50],
       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Form ${widget.index + 1}',
                  style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                  onPressed: widget.onDelete,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  iconSize: 20,
                )
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Nome Completo',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person, size: 16),
                contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                isDense: true,
              ),
              style: const TextStyle(fontSize: 12),
              initialValue: widget.formulario.nomeCompleto,
              onChanged: (value) {
                widget.formulario.nomeCompleto = value;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _dataController,
              decoration: const InputDecoration(
                labelText: 'Data de Nascimento',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_today, size: 16),
                hintText: 'DD/MM/AAAA',
                contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                isDense: true,
              ),
              style: const TextStyle(fontSize: 12),
              readOnly: true,
              onTap: () => _selecionarData(context),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Sexo',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.people, size: 16),
                contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                isDense: true,
              ),
              style: const TextStyle(fontSize: 12),
              value: widget.formulario.sexo.isEmpty ? null : widget.formulario.sexo,
              hint: const Text('Selecione', style: TextStyle(fontSize: 12)),
              items: const [
                DropdownMenuItem(value: 'Homem', child: Text('Homem', style: TextStyle(fontSize: 12))),
                DropdownMenuItem(value: 'Mulher', child: Text('Mulher', style: TextStyle(fontSize: 12))),
              ],
              onChanged: (value) {
                setState(() {
                  widget.formulario.sexo = value!;
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'data_store.dart';
import 'shopping_item.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DataStore.instance.init();
  runApp(const CompraInteligenteApp());
}

class CompraInteligenteApp extends StatelessWidget {
  const CompraInteligenteApp({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF23834D);
    return MaterialApp(
      title: 'Compra Inteligente Chile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        scaffoldBackgroundColor: const Color(0xFFF7F8F7),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F8F7),
          foregroundColor: Color(0xFF17251C),
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFE7ECE8)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE0E7E2)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE0E7E2)),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  List<ShoppingItem> _items = [];
  final _currency = NumberFormat.currency(locale: 'es_CL', symbol: '\$', decimalDigits: 0);
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await DataStore.instance.getItems();
    if (mounted) setState(() => _items = items);
  }

  double get _planned => _items.fold(0, (sum, item) => sum + item.price * item.quantity);
  double get _bought => _items.where((e) => e.purchased)
      .fold(0, (sum, item) => sum + item.price * item.quantity);

  Future<void> _addItem({String? imagePath}) async {
    final name = TextEditingController();
    final quantity = TextEditingController(text: '1');
    final price = TextEditingController(text: '0');
    String category = 'Alimentos';
    String supermarket = 'Sin asignar';

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          title: const Text('Agregar producto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del producto',
                    hintText: 'Ej. Leche descremada 1 L',
                    prefixIcon: Icon(Icons.shopping_bag_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: TextField(
                    controller: quantity,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Cantidad'),
                  )),
                  const SizedBox(width: 10),
                  Expanded(child: TextField(
                    controller: price,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Precio unitario'),
                  )),
                ]),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  items: const ['Alimentos', 'Limpieza', 'Higiene', 'Bebidas',
                    'Mascotas', 'Congelados', 'Otros']
                    .map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                  onChanged: (v) => setDialog(() => category = v ?? category),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: supermarket,
                  decoration: const InputDecoration(labelText: 'Supermercado'),
                  items: const ['Sin asignar', 'Líder', 'Jumbo', 'Santa Isabel',
                    'Unimarc', 'Tottus', 'Acuenta', 'Otro']
                    .map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                  onChanged: (v) => setDialog(() => supermarket = v ?? supermarket),
                ),
                if (imagePath != null) ...[
                  const SizedBox(height: 8),
                  const Row(children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 18),
                    SizedBox(width: 6),
                    Text('Fotografía seleccionada'),
                  ]),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (name.text.trim().isEmpty) return;
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );

    if (result == true) {
      final item = ShoppingItem(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name.text.trim(),
        quantity: (double.tryParse(quantity.text.replaceAll(',', '.')) ?? 1).clamp(0.01, 9999).toDouble(),
        price: (double.tryParse(price.text.replaceAll('.', '').replaceAll(',', '.')) ?? 0).clamp(0, 999999999).toDouble(),
        category: category,
        supermarket: supermarket,
        imagePath: imagePath,
        createdAt: DateTime.now().toIso8601String(),
      );
      await DataStore.instance.addItem(item);
      await _load();
    }
  }

  Future<void> _addPhoto() async {
    final image = await _picker.pickImage(source: ImageSource.camera, imageQuality: 75);
    if (image != null) await _addItem(imagePath: image.path);
  }

  Future<void> _toggle(ShoppingItem item, bool value) async {
    await DataStore.instance.updateItem(item.copyWith(purchased: value));
    await _load();
  }

  Future<void> _delete(ShoppingItem item) async {
    await DataStore.instance.deleteItem(item.id);
    await _load();
  }

  Future<void> _clearBought() async {
    await DataStore.instance.deletePurchased();
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _homePage(),
      _listPage(),
      _historyPage(),
      _profilePage(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compra Inteligente', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Agregar producto',
            onPressed: () => _addItem(),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: SafeArea(child: pages[_tab]),
      floatingActionButton: _tab == 1
          ? FloatingActionButton.extended(
              onPressed: () => _addItem(),
              icon: const Icon(Icons.add),
              label: const Text('Agregar'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.checklist_outlined), selectedIcon: Icon(Icons.checklist), label: 'Listas'),
          NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'Historial'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }

  Widget _homePage() {
    final pending = _items.where((e) => !e.purchased).length;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('¡Hola!', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          Text(DateFormat('MMMM yyyy', 'es_CL').format(DateTime.now()),
              style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: _metric('Total estimado', _currency.format(_planned), Icons.account_balance_wallet_outlined, const Color(0xFFE5F3E9))),
            const SizedBox(width: 12),
            Expanded(child: _metric('Pendientes', '$pending', Icons.shopping_cart_outlined, const Color(0xFFE9EFFB))),
          ]),
          const SizedBox(height: 12),
          _metric('Total marcado como comprado', _currency.format(_bought), Icons.check_circle_outline, const Color(0xFFFFF3DF)),
          const SizedBox(height: 24),
          Row(children: [
            const Expanded(child: Text('Mi lista de compras', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            TextButton(onPressed: () => setState(() => _tab = 1), child: const Text('Ver lista')),
          ]),
          if (_items.isEmpty)
            _emptyState()
          else
            ..._items.take(5).map(_itemTile),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: _addPhoto,
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Agregar producto con fotografía'),
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, String value, IconData icon, Color background) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(backgroundColor: background, child: Icon(icon, color: const Color(0xFF23834D))),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(color: Colors.black54, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
        ]),
      ),
    );
  }

  Widget _listPage() {
    final groups = <String, List<ShoppingItem>>{};
    for (final item in _items) {
      groups.putIfAbsent(item.category, () => []).add(item);
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Mis compras', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('${_items.where((e) => e.purchased).length} de ${_items.length} productos comprados',
            style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 14),
        if (_items.isEmpty) _emptyState(),
        ...groups.entries.map((entry) => Card(
          child: ExpansionTile(
            initiallyExpanded: true,
            title: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${entry.value.length} productos'),
            children: entry.value.map(_itemTile).toList(),
          ),
        )),
        if (_items.any((e) => e.purchased))
          TextButton.icon(
            onPressed: _clearBought,
            icon: const Icon(Icons.delete_sweep_outlined),
            label: const Text('Eliminar productos comprados'),
          ),
      ],
    );
  }

  Widget _itemTile(ShoppingItem item) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      leading: Checkbox(
        value: item.purchased,
        onChanged: (v) => _toggle(item, v ?? false),
      ),
      title: Text(item.name,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          decoration: item.purchased ? TextDecoration.lineThrough : null,
          color: item.purchased ? Colors.black45 : null,
        )),
      subtitle: Text('${item.quantity} × ${_currency.format(item.price)} · ${item.supermarket}'),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(_currency.format(item.price * item.quantity), style: const TextStyle(fontWeight: FontWeight.bold)),
        PopupMenuButton<String>(
          onSelected: (v) { if (v == 'delete') _delete(item); },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'delete', child: Text('Eliminar')),
          ],
        ),
      ]),
    );
  }

  Widget _historyPage() {
    final boughtItems = _items.where((e) => e.purchased).toList();
    final byStore = <String, double>{};
    for (final item in boughtItems) {
      byStore[item.supermarket] = (byStore[item.supermarket] ?? 0) + item.price * item.quantity;
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Resumen de compras', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _metric('Total registrado como comprado', _currency.format(_bought), Icons.receipt_long_outlined, const Color(0xFFE5F3E9)),
        const SizedBox(height: 18),
        const Text('Gasto por supermercado', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        const SizedBox(height: 8),
        if (byStore.isEmpty)
          const Card(child: Padding(
            padding: EdgeInsets.all(18),
            child: Text('Cuando marques productos como comprados, verás aquí el resumen por supermercado.'),
          )),
        ...byStore.entries.map((e) => Card(
          child: ListTile(
            leading: const Icon(Icons.storefront_outlined),
            title: Text(e.key),
            trailing: Text(_currency.format(e.value), style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        )),
        const SizedBox(height: 12),
        const Text('Nota: esta primera versión resume los productos de la lista actual. El historial mensual permanente y la comparación entre meses se incorporarán en la siguiente etapa.'),
      ],
    );
  }

  Widget _profilePage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Mi cuenta', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        const Card(child: ListTile(
          leading: CircleAvatar(child: Icon(Icons.person_outline)),
          title: Text('Perfil local'),
          subtitle: Text('El registro de usuarios y la sincronización en la nube se habilitarán en una próxima versión.'),
        )),
        const Card(child: ListTile(
          leading: Icon(Icons.cloud_off_outlined),
          title: Text('Modo sin conexión'),
          subtitle: Text('Tus productos se guardan localmente en este dispositivo.'),
        )),
        const Card(child: ListTile(
          leading: Icon(Icons.sync_outlined),
          title: Text('Sincronización'),
          subtitle: Text('Preparada para incorporar una cuenta y sincronización segura.'),
        )),
        const Card(child: ListTile(
          leading: Icon(Icons.privacy_tip_outlined),
          title: Text('Privacidad'),
          subtitle: Text('Las fotografías seleccionadas se guardan como referencia local en esta versión.'),
        )),
      ],
    );
  }

  Widget _emptyState() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const Icon(Icons.shopping_basket_outlined, size: 44, color: Color(0xFF23834D)),
          const SizedBox(height: 10),
          const Text('Tu lista está vacía', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 4),
          const Text('Agrega tu primer producto para comenzar.', textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 12),
          FilledButton.icon(onPressed: () => _addItem(), icon: const Icon(Icons.add), label: const Text('Agregar producto')),
        ]),
      ),
    );
  }
}

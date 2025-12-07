import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/auth_provider.dart';
import '../../providers/waste_provider.dart';
import '../../providers/offer_provider.dart';
import '../../models/waste_type_model.dart';
import '../../widgets/common/info_card.dart';
import '../../widgets/warga/waste_item_card.dart';
import '../../widgets/warga/estimated_total_card.dart';
import '../../widgets/warga/add_waste_item_dialog.dart';

class JualSampahScreen extends StatefulWidget {
  const JualSampahScreen({super.key});

  @override
  State<JualSampahScreen> createState() => _JualSampahScreenState();
}

class _JualSampahScreenState extends State<JualSampahScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final List<WasteItem> _selectedItems = [];
  XFile? _selectedImage;

  @override
  void initState() {
    super.initState();
    _loadWasteTypes();
  }

  Future<void> _loadWasteTypes() async {
    await context.read<WasteProvider>().fetchWasteTypes();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jual Sampah')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const InfoCard(
                message:
                    'Pilih jenis sampah dan masukkan berat estimasi untuk mendapatkan penawaran harga',
              ),
              const SizedBox(height: 24),
              _buildSelectedItemsSection(),
              const SizedBox(height: 16),
              _buildAddItemButton(),
              if (_selectedItems.isNotEmpty) ...[
                const SizedBox(height: 24),
                _buildEstimatedTotal(),
                const SizedBox(height: 24),
                _buildNotesSection(),
                const SizedBox(height: 24),
                _buildSubmitButton(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedItemsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Jenis Sampah Dipilih',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        if (_selectedItems.isEmpty)
          _buildEmptyState()
        else
          ..._selectedItems.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return WasteItemCard(
              item: item,
              onRemove: () {
                setState(() {
                  _selectedItems.removeAt(index);
                });
              },
            );
          }),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                size: 48,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 12),
              Text(
                'Belum ada sampah dipilih',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddItemButton() {
    return OutlinedButton.icon(
      onPressed: _showAddItemDialog,
      icon: const Icon(Icons.add),
      label: const Text('Tambah Jenis Sampah'),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 48),
      ),
    );
  }

  Widget _buildEstimatedTotal() {
    final total = _selectedItems.fold(
      0.0,
      (sum, item) => sum + item.calculatedSubtotal,
    );
    return EstimatedTotalCard(total: total);
  }


  Widget _buildNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Catatan Tambahan',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _notesController,
          decoration: const InputDecoration(
            hintText: 'Contoh: Sampah sudah dipilah dan bersih',
          ),
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return Consumer<OfferProvider>(
      builder: (context, provider, child) {
        return ElevatedButton(
          onPressed: provider.isLoading ? null : _submitOffer,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 56),
          ),
          child: provider.isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Text(
                  'Kirim Penawaran',
                  style: TextStyle(fontSize: 16),
                ),
        );
      },
    );
  }

  void _showAddItemDialog() {
    final wasteProvider = context.read<WasteProvider>();

    if (wasteProvider.activeWasteTypes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada jenis sampah tersedia')),
      );
      return;
    }

    AddWasteItemDialog.show(
      context,
      wasteProvider.activeWasteTypes,
      (item) {
        setState(() {
          _selectedItems.add(item);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${item.wasteTypeName} ditambahkan'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 1),
          ),
        );
      },
    );
  }

  Future<void> _submitOffer() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tambahkan minimal 1 jenis sampah')),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final user = authProvider.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User tidak ditemukan')),
      );
      return;
    }

    final offerProvider = context.read<OfferProvider>();

    final offerId = await offerProvider.createOffer(
      wargaId: user.id,
      wargaName: user.name,
      wargaAddress: user.address,
      wargaPhone: user.phone,
      items: _selectedItems,
      imageUrl: _selectedImage?.path,
      notes: _notesController.text,
    );

    if (mounted) {
      if (offerId != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Penawaran berhasil dikirim!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengirim: ${offerProvider.error}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
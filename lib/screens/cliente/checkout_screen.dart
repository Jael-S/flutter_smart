import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/carrito.dart';
import '../../services/checkout_service.dart';

class CheckoutScreen extends StatefulWidget {
  final Carrito carrito;
  final VoidCallback onCompraExitosa;

  const CheckoutScreen({
    super.key,
    required this.carrito,
    required this.onCompraExitosa,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _direccionController = TextEditingController();
  final _barrioController = TextEditingController();
  final _telefono1Controller = TextEditingController();
  final _telefono2Controller = TextEditingController();
  final _notasController = TextEditingController();
  
  String? _departamentoSeleccionado;
  bool _isLoading = false;
  bool _showSuccess = false;
  Map<String, dynamic>? _ventaData;

  // Departamentos de Bolivia
  static const List<String> _departamentos = [
    'La Paz',
    'Santa Cruz',
    'Cochabamba',
    'Potosí',
    'Oruro',
    'Chuquisaca',
    'Tarija',
    'Pando',
    'Beni',
  ];

  @override
  void dispose() {
    _direccionController.dispose();
    _barrioController.dispose();
    _telefono1Controller.dispose();
    _telefono2Controller.dispose();
    _notasController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Construir dirección completa
      final direccion = _direccionController.text.trim();
      final barrio = _barrioController.text.trim();
      final departamento = _departamentoSeleccionado ?? '';
      
      final telefonos = [
        _telefono1Controller.text.trim(),
        _telefono2Controller.text.trim(),
      ].where((t) => t.isNotEmpty).toList();
      
      // Construir dirección completa
      final List<String> partesDireccion = [];
      if (direccion.isNotEmpty) partesDireccion.add(direccion);
      if (barrio.isNotEmpty) partesDireccion.add('Barrio: $barrio');
      if (departamento.isNotEmpty) partesDireccion.add('Depto: $departamento');
      if (telefonos.isNotEmpty) {
        partesDireccion.add('Tel: ${telefonos.join(', ')}');
      }
      
      final direccionCompleta = partesDireccion.join(', ');

      // Realizar compra con Stripe como método de pago
      final result = await CheckoutService.realizarCompra(
        metodoPago: 'stripe',
        direccionEntrega: direccionCompleta,
        notas: _notasController.text.trim().isNotEmpty
            ? _notasController.text.trim()
            : null,
      );

      if (mounted) {
        setState(() {
          _isLoading = false;
          _showSuccess = true;
          _ventaData = result['data'];
        });
        
        // Llamar callback después de un breve delay
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            widget.onCompraExitosa();
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Finalizar Compra'),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
      ),
      body: _showSuccess
          ? _buildSuccessView()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Resumen de compra
                    _buildPurchaseSummary(),
                    const SizedBox(height: 24),
                    // Formulario de entrega
                    _buildDeliveryForm(),
                    const SizedBox(height: 24),
                    // Botones
                    _buildActionButtons(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildPurchaseSummary() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Resumen de tu compra',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${widget.carrito.totalItems} artículos',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...widget.carrito.items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: item.productoImagen != null &&
                                item.productoImagen!.isNotEmpty
                            ? Image.network(
                                item.productoImagen!,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 50,
                                    height: 50,
                                    color: Colors.grey[200],
                                    child: const Icon(Icons.image,
                                        color: Colors.grey),
                                  );
                                },
                              )
                            : Container(
                                width: 50,
                                height: 50,
                                color: Colors.grey[200],
                                child: const Icon(Icons.image,
                                    color: Colors.grey),
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.productoNombre,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Bs. ${item.precioUnitario.toStringAsFixed(2)} c/u',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'CANTIDAD:',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[600],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2563EB),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${item.cantidad}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Bs. ${item.subtotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Subtotal',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  'Bs. ${widget.carrito.totalPrecio.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total a pagar',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Bs. ${widget.carrito.totalPrecio.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2563EB),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryForm() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.location_on, color: Colors.blue[700]),
                const SizedBox(width: 8),
                const Text(
                  'Información de Entrega',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Dirección/Avenida
            TextFormField(
              controller: _direccionController,
              decoration: const InputDecoration(
                labelText: 'Dirección / Avenida / Calle *',
                hintText: 'Ejemplo: Av. 6 de Agosto, Calle Murillo, etc.',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.home),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'La dirección es obligatoria';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            // Barrio
            TextFormField(
              controller: _barrioController,
              decoration: const InputDecoration(
                labelText: 'Barrio *',
                hintText: 'Ejemplo: Barrio Norte, Zona Sur, Centro',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_on),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El barrio es obligatorio';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            // Departamento (Dropdown)
            DropdownButtonFormField<String>(
              value: _departamentoSeleccionado,
              decoration: const InputDecoration(
                labelText: 'Departamento *',
                hintText: 'Selecciona un departamento',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_city),
              ),
              items: _departamentos.map((String departamento) {
                return DropdownMenuItem<String>(
                  value: departamento,
                  child: Text(departamento),
                );
              }).toList(),
              onChanged: (String? value) {
                setState(() {
                  _departamentoSeleccionado = value;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor selecciona un departamento';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            // Teléfono 1
            TextFormField(
              controller: _telefono1Controller,
              decoration: const InputDecoration(
                labelText: 'Teléfono de Referencia 1 *',
                hintText: 'Ejemplo: 70123456',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Al menos un teléfono es obligatorio';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            // Teléfono 2
            TextFormField(
              controller: _telefono2Controller,
              decoration: const InputDecoration(
                labelText: 'Teléfono de Referencia 2',
                hintText: 'Ejemplo: 70123456 (opcional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
            ),
            const SizedBox(height: 16),
            // Notas adicionales
            Row(
              children: [
                Icon(Icons.note, color: Colors.blue[700], size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Notas Adicionales',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Instrucciones especiales para la entrega (opcional)',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notasController,
              decoration: const InputDecoration(
                hintText: 'Ejemplo: Entregar en horario de oficina, llamar antes de llegar, etc.',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.all(16),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _isLoading ? null : () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Cancelar'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.payment),
                      SizedBox(width: 8),
                      Text(
                        'Continuar con el Pago',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessView() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle,
              size: 80,
              color: Colors.green[400],
            ),
            const SizedBox(height: 24),
            const Text(
              '¡Compra Realizada Exitosamente!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            if (_ventaData != null) ...[
              Text(
                'Venta #${_ventaData!['id_venta'] ?? 'N/A'}',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Total: Bs. ${_ventaData!['total'] ?? '0.00'}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2563EB),
                ),
              ),
            ],
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                widget.onCompraExitosa();
              },
              icon: const Icon(Icons.shopping_bag),
              label: const Text('Volver a la Tienda'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}



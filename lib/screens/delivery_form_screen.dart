import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cravely/core/constants/app_colors.dart';
import 'package:cravely/models/delivery_details.dart';
import 'package:cravely/screens/order_summary_screen.dart';
import 'package:cravely/state/cart_controller.dart';

/// Delivery information form with Indian phone & pincode validation.
class DeliveryFormScreen extends StatefulWidget {
  const DeliveryFormScreen({
    super.key,
    required this.onBackToHome,
    this.onExploreMenu,
  });

  final VoidCallback onBackToHome;
  final VoidCallback? onExploreMenu;

  @override
  State<DeliveryFormScreen> createState() => _DeliveryFormScreenState();
}

class _DeliveryFormScreenState extends State<DeliveryFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _houseController;
  late final TextEditingController _streetController;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _pincodeController;
  late final TextEditingController _addressController;
  late final TextEditingController _instructionsController;

  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final existing = CartScope.read(context).deliveryDetails;
    _nameController = TextEditingController(text: existing?.fullName ?? '');
    _phoneController = TextEditingController(text: existing?.phoneNumber ?? '');
    _houseController = TextEditingController(text: existing?.houseFlat ?? '');
    _streetController =
        TextEditingController(text: existing?.streetLocality ?? '');
    _cityController = TextEditingController(text: existing?.city ?? '');
    _stateController = TextEditingController(text: existing?.state ?? '');
    _pincodeController = TextEditingController(text: existing?.pincode ?? '');
    _addressController = TextEditingController(text: existing?.address ?? '');
    _instructionsController =
        TextEditingController(text: existing?.instructions ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _houseController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _addressController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final details = DeliveryDetails(
      fullName: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      houseFlat: _houseController.text.trim(),
      streetLocality: _streetController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      pincode: _pincodeController.text.trim(),
      instructions: _instructionsController.text.trim(),
    );

    CartScope.read(context).updateDeliveryDetails(details);

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => OrderSummaryScreen(
          onBackToHome: widget.onBackToHome,
          onExploreMenu: widget.onExploreMenu,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
      filled: true,
      fillColor: AppColors.surface,
      labelStyle: const TextStyle(
        color: AppColors.secondaryText,
        fontSize: 14,
      ),
      hintStyle: const TextStyle(
        color: AppColors.secondaryText,
        fontSize: 13.5,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFC0392B)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFC0392B), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth >= 600 ? 24.0 : 16.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(
            child: Material(
              color: AppColors.surface,
              shape: const CircleBorder(
                side: BorderSide(color: AppColors.border, width: 1),
              ),
              child: InkWell(
                onTap: () => Navigator.of(context).maybePop(),
                customBorder: const CircleBorder(),
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.mainText,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ),
        title: Text(
          'Delivery Details',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  12,
                  horizontalPadding,
                  24,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Where should we deliver?',
                        style: textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Enter your contact and delivery address to review your order.',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),

                      Text('Contact Information', style: textTheme.titleMedium),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: _inputDecoration(
                          label: 'Full Name *',
                          hint: 'e.g. Aarav Sharma',
                          icon: Icons.person_outline_rounded,
                        ),
                        validator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (trimmed.isEmpty ||
                              trimmed.length < 2 ||
                              !RegExp(r'^[a-zA-Z\s.]+$').hasMatch(trimmed)) {
                            return 'Please enter your full name.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        decoration: _inputDecoration(
                          label: 'Phone Number *',
                          hint: '10-digit mobile number',
                          icon: Icons.phone_outlined,
                        ),
                        validator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (!RegExp(r'^\d{10}$').hasMatch(trimmed)) {
                            return 'Enter a valid 10-digit phone number.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 22),

                      Text('Delivery Address', style: textTheme.titleMedium),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _houseController,
                              textInputAction: TextInputAction.next,
                              decoration: _inputDecoration(
                                label: 'House / Flat No.',
                                hint: 'e.g. Flat 302',
                                icon: Icons.home_outlined,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _pincodeController,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              decoration: _inputDecoration(
                                label: 'Pincode',
                                hint: '6 digits',
                                icon: Icons.pin_drop_outlined,
                              ),
                              validator: (value) {
                                final trimmed = value?.trim() ?? '';
                                if (trimmed.isNotEmpty &&
                                    !RegExp(r'^\d{6}$').hasMatch(trimmed)) {
                                  return 'Enter a valid 6-digit pincode.';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      TextFormField(
                        controller: _streetController,
                        textInputAction: TextInputAction.next,
                        decoration: _inputDecoration(
                          label: 'Street / Locality',
                          hint: 'e.g. 12th Main Road, Indiranagar',
                          icon: Icons.signpost_outlined,
                        ),
                      ),
                      const SizedBox(height: 14),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _cityController,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              decoration: _inputDecoration(
                                label: 'City',
                                hint: 'Bengaluru',
                                icon: Icons.location_city_outlined,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _stateController,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              decoration: _inputDecoration(
                                label: 'State',
                                hint: 'Karnataka',
                                icon: Icons.map_outlined,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      TextFormField(
                        controller: _addressController,
                        maxLines: 3,
                        textInputAction: TextInputAction.next,
                        decoration: _inputDecoration(
                          label: 'Complete Delivery Address *',
                          hint: 'Landmark, building name, floor, area...',
                          icon: Icons.location_on_outlined,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your complete delivery address.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      TextFormField(
                        controller: _instructionsController,
                        maxLines: 2,
                        textInputAction: TextInputAction.done,
                        decoration: _inputDecoration(
                          label: 'Delivery Instructions (Optional)',
                          hint: 'e.g. Ring the bell, leave at security desk',
                          icon: Icons.notes_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                12,
                horizontalPadding,
                12,
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text('Review Order'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

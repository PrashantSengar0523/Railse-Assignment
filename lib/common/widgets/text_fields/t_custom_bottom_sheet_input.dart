
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:task_manager/common/widgets/containers/rounded_container.dart';
import 'package:task_manager/common/widgets/text_fields/text_field.dart';
import 'package:task_manager/utils/constants/colors.dart';
import 'package:task_manager/utils/constants/sizes.dart';

class TCustomBottomSheetInput extends StatefulWidget {
  final TextEditingController? controller;
  final List<String> items;
  final String hintText;
  final bool enableSearch;
  final bool enabled;
  final void Function(String)? onChanged;

  const TCustomBottomSheetInput({
    super.key,
    this.controller,
    required this.items,
    this.hintText = "Tap to select",
    this.enableSearch = false,
    this.enabled = true,
    this.onChanged,
  });

  @override
  State<TCustomBottomSheetInput> createState() =>
      _TCustomBottomSheetInputState();
}

class _TCustomBottomSheetInputState extends State<TCustomBottomSheetInput> {
  final TextEditingController searchController = TextEditingController();
  List<String> filteredItems = [];

  @override
  void initState() {
    super.initState();
    filteredItems = widget.items;
  }

  void _showBottomSheet(BuildContext context) {
    if (!widget.enabled) return;

    Get.bottomSheet(
      StatefulBuilder(builder: (context, setState) {
        return TRoundedContainer(
          padding: const EdgeInsets.all(16),
          height: Get.height * 0.5,
          backgroundColor: Colors.white,
          radius: 16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.enableSearch)
                TTextField(
                  controller: searchController,
                  hintText: 'Search...',
                  prefixIcon: const Icon(
                    Iconsax.search_normal,
                    size: TSizes.iconSm,
                  ),
                  onChanged: (query) {
                    setState(() {
                      filteredItems = widget.items
                          .where((item) =>
                              item.toLowerCase().contains(query.toLowerCase()))
                          .toList();
                    });
                  },
                ),
              SizedBox(
                height: TSizes.spaceBtwInputFields,
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: TSizes.sm),
                  itemCount: filteredItems.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        widget.controller?.text = filteredItems[index];
                        widget.onChanged?.call(filteredItems[index]);
                        Get.back();
                      },
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              filteredItems[index],
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Radio<String>(
                            value: filteredItems[index],
                            groupValue: widget.controller?.text,
                            onChanged: (value) {
                              widget.controller?.text = value ?? '';
                              widget.onChanged?.call(value ?? '');
                              Get.back();
                            },
                            activeColor: TColors.primary,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      }),
      isScrollControlled: true,
    );
  }

  @override
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showBottomSheet(context),
      child: AbsorbPointer(
        absorbing:
            true, // Ensures the TTextField stays readOnly in gesture scope
        child: TTextField(
          controller: widget.controller ?? TextEditingController(),
          hintText: widget.hintText,
          readOnly: true,
          enabled: widget.enabled,
          suffixIcon: const Icon(Icons.arrow_drop_down_outlined,
              color: TColors.darkGrey),
          enableBorderColor: TColors.grey.withOpacity(0.5),
          textInputType: TextInputType.none, // Prevents keyboard popup
        ),
      ),
    );
  }

  @override
  void didUpdateWidget(covariant TCustomBottomSheetInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items != oldWidget.items) {
      setState(() {
        filteredItems = widget.items;
      });
    }
  }
}

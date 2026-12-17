

import 'package:material_ui/material_ui.dart';

class DialogScreen extends StatelessWidget {
  const DialogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),
      appBar: AppBar(
        title: const Text("Dialog Examples"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          dialogButton(
            "Information Dialog",
            Icons.info_outline,
            Colors.blue,
                () => showInfo(context),
          ),
          dialogButton(
            "Alert Dialog",
            Icons.warning_amber,
            Colors.orange,
                () => showAlert(context),
          ),
          dialogButton(
            "Delete / Confirm Dialog",
            Icons.delete_outline,
            Colors.red,
                () => showConfirm(context),
          ),
          dialogButton(
            "Date & Time Picker",
            Icons.calendar_today,
            Colors.purple,
                () => showDateTime(context),
          ),
          dialogButton(
            "Date Range Picker",
            Icons.date_range,
            Colors.teal,
                () => showRange(context),
          ),
          dialogButton(
            "Show SnackBar",
            Icons.message_outlined,
            Colors.green,
                () => showMessage(context, "Operation successful"),
          ),
          dialogButton(
            "Bottom Sheet with Input",
            Icons.edit_outlined,
            Colors.indigo,
                () => showInputSheet(context),
          ),
        ],
      ),
    );
  }

  // ================================
  // Reusable Button
  // ================================

  Widget dialogButton(
      String title,
      IconData icon,
      Color color,
      VoidCallback action,
      ) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: action,
      ),
    );
  }

  // ================================
  // 1. Information Dialog
  // ================================

  void showInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          icon: const Icon(
            Icons.info_outline,
            color: Colors.blue,
            size: 45,
          ),
          title: const Text("Information"),
          content: const Text(
            "Your profile has been updated successfully.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  // ================================
  // 2. Alert Dialog
  // ================================

  void showAlert(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          icon: const Icon(
            Icons.warning_amber,
            color: Colors.orange,
            size: 45,
          ),
          title: const Text("Warning"),
          content: const Text(
            "Please check your internet connection.",
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }

  // ================================
  // 3. Delete / Confirm Dialog
  // ================================

  Future<void> showConfirm(BuildContext context) async {
    bool? result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          icon: const Icon(
            Icons.delete_outline,
            color: Colors.red,
            size: 45,
          ),
          title: const Text("Delete Product?"),
          content: const Text(
            "Are you sure you want to delete this product?"
                "\nThis action cannot be undone.",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text("Cancel"),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );

    if (!context.mounted) return;

    if (result == true) {
      showMessage(context, "Product deleted successfully");
    } else {
      showMessage(context, "Operation cancelled");
    }
  }

  // ================================
  // 4. Date & Time Picker
  // ================================

  Future<void> showDateTime(BuildContext context) async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (date == null || !context.mounted) return;

    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time == null || !context.mounted) return;

    DateTime selectedDateTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    showMessage(
      context,
      "Selected: $selectedDateTime",
    );
  }

  // ================================
  // 5. Date Range Picker
  // ================================

  Future<void> showRange(BuildContext context) async {
    DateTimeRange? range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: DateTimeRange(
        start: DateTime.now(),
        end: DateTime.now().add(
          const Duration(days: 7),
        ),
      ),
    );

    if (range == null || !context.mounted) return;

    int days = range.duration.inDays;

    showMessage(
      context,
      "Selected duration: $days days",
    );

    print("Start: ${range.start}");
    print("End: ${range.end}");
  }

  // ================================
  // 6. SnackBar
  // ================================

  void showMessage(
      BuildContext context,
      String message,
      ) {
    ScaffoldMessenger.of(context)
        .hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Container(
          decoration:   BoxDecoration(
            color: Colors.red
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline,
                color: Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(message),
              ),
            ],
          ),
        ),
        backgroundColor: Colors.black87,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        action: SnackBarAction(
          label: "Close",
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context)
                .hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  // ================================
  // 7. Bottom Sheet with Input
  // ================================

  Future<void> showInputSheet(BuildContext context) async {
    String name = "";

    String? result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            10,
            20,
            MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Update Profile",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "Enter your new name below.",
                style: TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 24),

              TextField(
                autofocus: true,
                onChanged: (value) {
                  name = value;
                },
                decoration: InputDecoration(
                  labelText: "Your Name",
                  prefixIcon: const Icon(
                    Icons.person_outline,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: () {
                    if (name.trim().isNotEmpty) {
                      Navigator.pop(context, name.trim());
                    }
                  },
                  child: const Text("Save"),
                ),
              ),

              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (result != null && context.mounted) {
      showMessage(context, "Welcome, $result");
    }
  }
}

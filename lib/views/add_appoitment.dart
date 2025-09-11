import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pawfect_care/controllers/appointment_controller.dart';
import 'package:pawfect_care/models/appointment_model.dart';
import 'package:provider/provider.dart';

class AppointmentScreen extends StatefulWidget {
  @override
  _AppointmentScreenState createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  final List<String> _pets = ['Max', 'Luna', 'Rocky']; 
  final List<String> _vets = ['Dr. Smith', 'Dr. Johnson', 'Dr. Williams']; 

  // Form controllers
  final _petController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  final _vetController = TextEditingController();
  final _reasonController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AppointmentController>(context, listen: false).loadAppointments();
    });
  }

  @override
  void dispose() {
    _petController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _vetController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
        _timeController.text = picked.format(context);
      });
    }
  }

  Future<void> _addAppointment(BuildContext context) async {
    if (_petController.text.isEmpty ||
        _vetController.text.isEmpty ||
        _reasonController.text.isEmpty ||
        _dateController.text.isEmpty ||
        _timeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    final dateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    await Provider.of<AppointmentController>(context, listen: false)
        .bookAppointment(
      petId: _petController.text,
      dateTime: dateTime,
      withWhom: _vetController.text,
      reason: _reasonController.text,
    );

    Navigator.of(context).pop();

    // Clear form
    _petController.clear();
    _dateController.clear();
    _timeController.clear();
    _vetController.clear();
    _reasonController.clear();
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'scheduled':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildAppointmentCard(BuildContext context, Appointment appointment) {
    final controller = Provider.of<AppointmentController>(context, listen: false);

    return Card(
      elevation: 3,
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Appointment for ${appointment.petId}',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(appointment.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    appointment.status.toUpperCase(),
                    style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text('With: ${appointment.withWhom}', style: TextStyle(fontSize: 16)),
            Text('Date: ${DateFormat('yyyy-MM-dd').format(appointment.dateTime)}', style: TextStyle(fontSize: 16)),
            Text('Time: ${DateFormat('HH:mm').format(appointment.dateTime)}', style: TextStyle(fontSize: 16)),
            Text('Reason: ${appointment.reason}', style: TextStyle(fontSize: 16)),
            SizedBox(height: 16),

            if (appointment.status.toLowerCase() == 'scheduled' ||
                appointment.status.toLowerCase() == 'pending')
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => controller.cancelAppointment(appointment.id),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: Text('Cancel Appointment'),
                ),
              ),
          ],
        ),
      ),
    );
  }


  //////////////

  Widget _buildAddAppointmentModal(BuildContext context) {
    return AlertDialog(
      title: Text('Schedule New Appointment'),
      content: SingleChildScrollView(
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: _pets.contains(_petController.text) ? _petController.text : null,
              decoration: InputDecoration(labelText: 'Select Pet', border: OutlineInputBorder()),
              items: _pets.map((pet) => DropdownMenuItem(value: pet, child: Text(pet))).toList(),
              onChanged: (value) => setState(() => _petController.text = value!),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _dateController,
              decoration: InputDecoration(
                labelText: 'Date',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
              readOnly: true,
              onTap: () => _selectDate(context),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _timeController,
              decoration: InputDecoration(
                labelText: 'Time',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.access_time),
              ),
              readOnly: true,
              onTap: () => _selectTime(context),
            ),
            SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _vets.contains(_vetController.text) ? _vetController.text : null,
              decoration: InputDecoration(labelText: 'Select Veterinarian', border: OutlineInputBorder()),
              items: _vets.map((vet) => DropdownMenuItem(value: vet, child: Text(vet))).toList(),
              onChanged: (value) => setState(() => _vetController.text = value!),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _reasonController,
              decoration: InputDecoration(labelText: 'Reason for Appointment', border: OutlineInputBorder()),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('Cancel')),
        ElevatedButton(onPressed: () => _addAppointment(context), child: Text('Schedule Appointment')),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppointmentController>(
      builder: (context, controller, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text('Appointment Management'),
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
          ),
          body: controller.isLoading
              ? Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Upcoming Appointments',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                    Expanded(
                      child: controller.appointments.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.calendar_today, size: 64, color: Colors.grey),
                                  SizedBox(height: 16),
                                  Text('No appointments scheduled',
                                      style: TextStyle(fontSize: 18, color: Colors.grey)),
                                  Text('Schedule your first appointment', style: TextStyle(color: Colors.grey)),
                                ],
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: controller.loadAppointments,
                              child: ListView.builder(
                                itemCount: controller.appointments.length,
                                itemBuilder: (context, index) =>
                                    _buildAppointmentCard(context, controller.appointments[index]),
                              ),
                            ),
                    ),
                  ],
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              showDialog(context: context, builder: (context) => _buildAddAppointmentModal(context));
            },
            child: Icon(Icons.add),
            backgroundColor: Colors.blue,
          ),
        );
      },
    );
  }
}

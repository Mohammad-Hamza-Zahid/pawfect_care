import 'package:flutter/material.dart';
import 'package:pawfect_care/models/appointment_model.dart';
import 'package:pawfect_care/services/appointment_service.dart';
import 'package:intl/intl.dart';

class AppointmentScreen extends StatefulWidget {
  @override
  _AppointmentScreenState createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  final AppointmentService _appointmentService = AppointmentService();
  final List<Appointment> _appointments = [];
  final List<String> _pets = ['Max', 'Luna', 'Rocky']; // Sample pets
  final List<String> _vets = ['Dr. Smith', 'Dr. Johnson', 'Dr. Williams']; // Sample vets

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
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    final appointments = await _appointmentService.fetchAppointments();
    setState(() {
      _appointments.clear();
      _appointments.addAll(appointments);
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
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

  Future<void> _addAppointment() async {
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

    final appointment = await _appointmentService.bookAppointment(
  petId: _petController.text,
  dateTime: dateTime,
  withWhom: _vetController.text,
  reason: _reasonController.text,
  status: 'pending',  
);

    setState(() {
      _appointments.add(appointment);
    });

    // Clear form
    _petController.clear();
    _dateController.clear();
    _timeController.clear();
    _vetController.clear();
    _reasonController.clear();

    Navigator.of(context).pop();
  }

  Future<void> _cancelAppointment(String id) async {
    final success = await _appointmentService.cancelAppointment(id);
    if (success) {
      setState(() {
        final index = _appointments.indexWhere((a) => a.id == id);
        if (index != -1) {
          _appointments[index].status = 'cancelled';
        }
      });
    }
  }

  Widget _buildAppointmentCard(Appointment appointment) {
    return Card(
      elevation: 3,
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Appointment for ${appointment.petId}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: appointment.status == 'scheduled'
                        ? Colors.green
                        : Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    appointment.status.toUpperCase(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              'With: ${appointment.withWhom}',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 4),
            Text(
              'Date: ${DateFormat('yyyy-MM-dd').format(appointment.dateTime)}',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 4),
            Text(
              'Time: ${DateFormat('HH:mm').format(appointment.dateTime)}',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 4),
            Text(
              'Reason: ${appointment.reason}',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 16),
            if (appointment.status == 'scheduled')
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    onPressed: () => _cancelAppointment(appointment.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    child: Text('Cancel Appointment'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddAppointmentModal() {
    return AlertDialog(
      title: Text('Schedule New Appointment'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: _petController.text.isEmpty ? null : _petController.text,
              decoration: InputDecoration(
                labelText: 'Select Pet',
                border: OutlineInputBorder(),
              ),
              items: _pets.map((String pet) {
                return DropdownMenuItem<String>(
                  value: pet,
                  child: Text(pet),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _petController.text = value!;
                });
              },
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
              value: _vetController.text.isEmpty ? null : _vetController.text,
              decoration: InputDecoration(
                labelText: 'Select Veterinarian',
                border: OutlineInputBorder(),
              ),
              items: _vets.map((String vet) {
                return DropdownMenuItem<String>(
                  value: vet,
                  child: Text(vet),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _vetController.text = value!;
                });
              },
            ),
            SizedBox(height: 16),
            TextField(
              controller: _reasonController,
              decoration: InputDecoration(
                labelText: 'Reason for Appointment',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _addAppointment,
          child: Text('Schedule Appointment'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Appointment Management'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Upcoming Appointments',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: _appointments.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_today, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No appointments scheduled',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Schedule your first appointment',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadAppointments,
                    child: ListView.builder(
                      itemCount: _appointments.length,
                      itemBuilder: (context, index) {
                        return _buildAppointmentCard(_appointments[index]);
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => _buildAddAppointmentModal(),
          );
        },
        child: Icon(Icons.add),
        backgroundColor: Colors.blue,
      ),
    );
  }
}
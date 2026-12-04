
import 'package:fit_track_pro/features/workouts/models/workout_model.dart';
import 'package:flutter/material.dart';

class AddWorkoutScreen extends StatefulWidget {
  
  final WorkoutModel? workoutToEdit;

  const AddWorkoutScreen({
    super.key,
    this.workoutToEdit,
  });

  @override
  State<AddWorkoutScreen> createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends State<AddWorkoutScreen> {

  final _formKey = GlobalKey<FormState>();

  
  final _titleController = TextEditingController();
  final _durationController = TextEditingController();

  
  String _selectedCategory = "Fuerza";


  final List<String> _categories = [
    "Fuerza",
    "Cardio",
    "Flexibilidad"
  ];


  @override
  void initState() {
    super.initState();

    
    if (widget.workoutToEdit != null) {

      _titleController.text = widget.workoutToEdit!.title;

      _durationController.text =
          widget.workoutToEdit!.durationMinutes.toString();

      _selectedCategory = widget.workoutToEdit!.category;
    }
  }

  
  void _guardarRutina() {

    if (_formKey.currentState!.validate()) {

      final newWorkout = WorkoutModel(


        localId: widget.workoutToEdit?.localId,

        title: _titleController.text.trim(),

        category: _selectedCategory,

        durationMinutes: int.parse(_durationController.text),
      );

      
      Navigator.pop(context, newWorkout);
    }
  }

  
  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        
        title: Text(
          widget.workoutToEdit == null
              ? "Crear Nueva Rutina"
              : "Editar Rutina",
        ),

        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),

      body: Padding(

        padding: const EdgeInsets.all(16),

        child: Form(

          key: _formKey,

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [

             
              TextFormField(

                controller: _titleController,

                decoration: const InputDecoration(
                  labelText: "Nombre",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),

                validator: (value) {

                  if (value == null || value.trim().isEmpty) {
                    return "Por favor ingresa un nombre";
                  }

                  if (value.trim().length < 3) {
                    return "El nombre es muy corto";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              
              DropdownButtonFormField<String>(

                initialValue: _selectedCategory,

                decoration: const InputDecoration(
                  labelText: "Categoría",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),

                items: _categories.map((String category) {

                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );

                }).toList(),

                onChanged: (String? newValue) {

                  if (newValue != null) {
                    setState(() {
                      _selectedCategory = newValue;
                    });
                  }
                },
              ),

              const SizedBox(height: 20),

             
              TextFormField(

                controller: _durationController,

                keyboardType: TextInputType.number,

                decoration: const InputDecoration(
                  labelText: "Duración (minutos)",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.timer),
                ),

                validator: (value) {

                  if (value == null || value.isEmpty) {
                    return "Ingresa los minutos";
                  }

                  final duration = int.tryParse(value);

                  if (duration == null) {
                    return "Solo se permiten valores numéricos";
                  }

                  if (duration <= 0) {
                    return "La duración debe ser mayor a 0";
                  }

                  return null;
                },
              ),

              const Spacer(),

              
              ElevatedButton(

                onPressed: _guardarRutina,

                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                child: Text(

                  
                  widget.workoutToEdit == null
                      ? "Guardar Rutina"
                      : "Actualizar Rutina",

                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

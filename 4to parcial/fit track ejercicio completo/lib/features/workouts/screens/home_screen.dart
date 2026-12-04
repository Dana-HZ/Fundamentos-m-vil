
import 'package:fit_track_pro/core/storage/local_storage_services.dart';
import 'package:fit_track_pro/features/auth/screens/login_screen.dart';
import 'package:fit_track_pro/features/workouts/models/workout_model.dart';
import 'package:fit_track_pro/features/workouts/screens/add_workout_screen.dart';
import 'package:fit_track_pro/features/workouts/services/local_workout_service.dart';
import 'package:fit_track_pro/features/weight/screens/weight_screen.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  
  final LocalWorkoutService _dbService = LocalWorkoutService();

  
  List<WorkoutModel> _workouts = [];


  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    
    _loadWorkouts();
  }

  
  Future<void> _loadWorkouts() async {

    setState(() {
      _isLoading = true;
    });

    try {

      final workouts = await _dbService.getWorkouts();

      if (!mounted) return;

      setState(() {
        _workouts = workouts;
        _isLoading = false;
      });

    } catch (e) {

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al cargar rutinas: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  
  void _logout() async {

    final storage = LocalStorageService();

    await storage.deleteToken();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => LoginScreen(),
      ),
      (Route<dynamic> route) => false,
    );
  }

  
  Future<void> _navigateToAddWorkout() async {

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddWorkoutScreen(),
      ),
    );

    
    if (result != null && result is WorkoutModel) {

      
      await _dbService.insertWorkout(result);

      if (!mounted) return;

      
      await _loadWorkouts();

      if (!mounted) return;

  
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Rutina creada exitosamente"),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  
  Future<void> _navegarYEditarRutina(WorkoutModel workout) async {

    
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddWorkoutScreen(
          workoutToEdit: workout,
        ),
      ),
    );

   
    if (result != null && result is WorkoutModel) {

      
      await _dbService.updateWorkout(result);

      if (!mounted) return;

      
      await _loadWorkouts();

      if (!mounted) return;

      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Rutina actualizada"),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  
  Future<void> _deleteWorkout(int id) async {

    await _dbService.deleteWorokout(id);

    if (!mounted) return;

    
    await _loadWorkouts();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Rutina eliminada"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text("Mis entrenamientos"),

        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,

        actions: [

          
          IconButton(

            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const WeightScreen(),
                ),
              );
            },

            icon: const Icon(Icons.monitor_weight),

            tooltip: "Registro de peso",
          ),

          
          IconButton(

            onPressed: () {

              showDialog(
                context: context,

                builder: (context) => AlertDialog(

                  title: const Text('¿Cerrar sesión?'),

                  content: const Text(
                    'Tendrás que volver a iniciar tus datos',
                  ),

                  actions: [

                    TextButton(

                      onPressed: () {
                        Navigator.pop(context);
                      },

                      child: const Text('Cancelar'),
                    ),

                    ElevatedButton(

                      onPressed: () {
                        Navigator.pop(context);
                        _logout();
                      },

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),

                      child: const Text(
                        "Salir",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              );
            },

            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      
      body: _isLoading

         
          ? const Center(
              child: CircularProgressIndicator(),
            )

          
          : _workouts.isEmpty

              ? const Center(
                  child: Text("No tienes rutinas creadas"),
                )

        
              : ListView.builder(

                  itemCount: _workouts.length,

                  itemBuilder: (context, index) {

                    final workout = _workouts[index];

                    return Card(

                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),

                      child: ListTile(

                        
                        onTap: () {
                          _navegarYEditarRutina(workout);
                        },

                        leading: const CircleAvatar(
                          child: Icon(Icons.fitness_center),
                        ),

                        title: Text(
                          workout.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        subtitle: Text(
                          '${workout.category} - ${workout.durationMinutes} min',
                        ),

                        
                        trailing: IconButton(

                          onPressed: () {
                            if (workout.localId != null) {
                              _deleteWorkout(workout.localId!);
                            }
                          },

                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    );
                  },
                ),

    
      floatingActionButton: FloatingActionButton(

        onPressed: _navigateToAddWorkout,

        child: const Icon(Icons.add),
      ),
    );
  }
}

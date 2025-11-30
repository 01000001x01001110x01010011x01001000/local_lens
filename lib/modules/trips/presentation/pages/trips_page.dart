import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:local_lens/core/di/injection.dart';
import '../bloc/trips_bloc.dart';
import '../bloc/trips_event.dart';
import '../bloc/trips_state.dart';

class TripsPage extends StatelessWidget {
  const TripsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TripsBloc>()..add(LoadTrips()),
      child: const TripsView(),
    );
  }
}

class TripsView extends StatelessWidget {
  const TripsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      body: BlocBuilder<TripsBloc, TripsState>(
        builder: (context, state) {
          if (state is TripsLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TripsLoaded) {
            if (state.trips.isEmpty) {
              return const Center(child: Text('No trips yet. Plan one!'));
            }
            return ListView.builder(
              itemCount: state.trips.length,
              itemBuilder: (context, index) {
                final trip = state.trips[index];
                return ListTile(
                  leading: const Icon(Icons.flight_takeoff),
                  title: Text(trip.title),
                  subtitle: Text(trip.date.toString().split(' ')[0]),
                  trailing: const Icon(Icons.chevron_right),
                );
              },
            );
          } else if (state is TripsError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          return const Center(child: Text('Start by loading trips.'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Add new trip
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

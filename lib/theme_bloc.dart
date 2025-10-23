import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'theme_event.dart';
part 'theme_state.dart';

const String _themeKey = 'preferredTheme';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  final SharedPreferences prefs;

  ThemeBloc(this.prefs) : super(const ThemeState(ThemeMode.light)) {
    on<ThemeLoaded>(_onThemeLoaded);
    on<ThemeToggled>(_onThemeToggled);
  }

  void _onThemeLoaded(ThemeLoaded event, Emitter<ThemeState> emit) {
    final isDark = prefs.getBool(_themeKey);
    final mode = isDark == true ? ThemeMode.dark : ThemeMode.light;
    emit(ThemeState(mode));
  }

  void _onThemeToggled(ThemeToggled event, Emitter<ThemeState> emit) async {
    final newMode = state.mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    await prefs.setBool(_themeKey, newMode == ThemeMode.dark);
    emit(ThemeState(newMode));
  }
}
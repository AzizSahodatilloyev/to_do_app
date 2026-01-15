import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/features/settings/bloc/settings_event.dart';
import 'package:to_do_app/features/settings/bloc/settings_state.dart';
import 'package:to_do_app/features/settings/data/repositories/settings_repo.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRepo settingsRepository;

  SettingsBloc(this.settingsRepository) : super(SettingsInit()) {
    on<SettingsLoad>(_onLoadRequested);
    on<SettingsThemeChanged>(_onThemeChanged);
    on<SettingsLanguageChanged>(_onLanguageChanged);
  }

  Future<void> _onLoadRequested(SettingsLoad event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());
    try {
      final themeMode = await settingsRepository.getThemeMode();
      final language = await settingsRepository.getLanguage();
      emit(SettingsLoaded(themeMode: themeMode, language: language));
    } catch (e) {
      emit(SettingsLoaded(themeMode: 'light', language: 'en'));
    }
  }

  Future<void> _onThemeChanged(SettingsThemeChanged event, Emitter<SettingsState> emit) async {
    await settingsRepository.saveThemeMode(event.themeMode);
    final language = await settingsRepository.getLanguage();
    emit(SettingsLoaded(themeMode: event.themeMode, language: language));
  }

  Future<void> _onLanguageChanged(SettingsLanguageChanged event, Emitter<SettingsState> emit) async {
    await settingsRepository.saveLanguage(event.language);
    final themeMode = await settingsRepository.getThemeMode();
    emit(SettingsLoaded(themeMode: themeMode, language: event.language));
  }
}
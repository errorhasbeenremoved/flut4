import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _notesKey = 'notesData';

class Note extends Equatable {
  final String id;
  final String content;

  const Note({required this.id, required this.content});

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'] as String,
      content: json['content'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
    };
  }

  Note copyWith({
    String? id,
    String? content,
  }) {
    return Note(
      id: id ?? this.id,
      content: content ?? this.content,
    );
  }

  @override
  List<Object> get props => [id, content];
}

abstract class NotesEvent extends Equatable {
  const NotesEvent();
  @override
  List<Object> get props => [];
}

class NotesLoaded extends NotesEvent {}

class NotesSaved extends NotesEvent {
  final List<Note> notes;
  const NotesSaved(this.notes);
  @override
  List<Object> get props => [notes];
}

class AddNote extends NotesEvent {
  final String content;
  const AddNote(this.content);
  @override
  List<Object> get props => [content];
}

class DeleteNote extends NotesEvent {
  final String id;
  const DeleteNote(this.id);
  @override
  List<Object> get props => [id];
}

class SearchNotes extends NotesEvent {
  final String term;
  const SearchNotes(this.term);
  @override
  List<Object> get props => [term];
}

class NotesState extends Equatable {
  final List<Note> allNotes;
  final List<Note> filteredNotes;
  final String searchTerm;

  const NotesState({
    this.allNotes = const [],
    this.filteredNotes = const [],
    this.searchTerm = '',
  });

  NotesState copyWith({
    List<Note>? allNotes,
    List<Note>? filteredNotes,
    String? searchTerm,
  }) {
    return NotesState(
      allNotes: allNotes ?? this.allNotes,
      filteredNotes: filteredNotes ?? this.filteredNotes,
      searchTerm: searchTerm ?? this.searchTerm,
    );
  }

  @override
  List<Object> get props => [allNotes, filteredNotes, searchTerm];
}

class NotesBloc extends Bloc<NotesEvent, NotesState> {
  final SharedPreferences prefs;

  NotesBloc(this.prefs) : super(const NotesState()) {
    on<NotesLoaded>(_onNotesLoaded);
    on<NotesSaved>(_onNotesSaved);
    on<AddNote>(_onAddNote);
    on<DeleteNote>(_onDeleteNote);
    on<SearchNotes>(_onSearchNotes);

    add(NotesLoaded());
  }

  void _onNotesLoaded(NotesLoaded event, Emitter<NotesState> emit) {
    try {
      final jsonString = prefs.getString(_notesKey);
      if (jsonString != null) {
        final List<dynamic> jsonList = jsonDecode(jsonString);
        final loadedNotes = jsonList.map((j) => Note.fromJson(j)).toList();

        emit(_filterNotes(loadedNotes, state.searchTerm));
        return;
      }
    } catch (e) {
      print('Ошибка при загрузке заметок: $e');
    }

    emit(_filterNotes([], state.searchTerm));
    add(AddNote("Привет! Это первая заметка."));
    add(AddNote("Не забудьте про темную и светлую тему."));
    add(AddNote("Карточки заметки стилизованы через ThemeExtension!"));
  }

  Future<void> _onNotesSaved(NotesSaved event, Emitter<NotesState> emit) async {
    try {
      final jsonList = event.notes.map((note) => note.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      await prefs.setString(_notesKey, jsonString);
    } catch (e) {
      print('Ошибка при сохранении заметок: $e');
    }
  }

  void _onAddNote(AddNote event, Emitter<NotesState> emit) {
    if (event.content.trim().isEmpty) return;
    final newNote = Note(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: event.content,
    );
    final updatedNotes = List<Note>.from(state.allNotes)..insert(0, newNote);
    emit(_filterNotes(updatedNotes, state.searchTerm));

    add(NotesSaved(updatedNotes));
  }

  void _onDeleteNote(DeleteNote event, Emitter<NotesState> emit) {
    final updatedNotes =
        state.allNotes.where((note) => note.id != event.id).toList();
    emit(_filterNotes(updatedNotes, state.searchTerm));

    add(NotesSaved(updatedNotes));
  }

  void _onSearchNotes(SearchNotes event, Emitter<NotesState> emit) {
    emit(_filterNotes(state.allNotes, event.term));
  }

  NotesState _filterNotes(List<Note> allNotes, String searchTerm) {
    if (searchTerm.isEmpty) {
      return state.copyWith(
        allNotes: allNotes,
        filteredNotes: allNotes,
        searchTerm: searchTerm,
      );
    }
    final filtered = allNotes
        .where((note) =>
            note.content.toLowerCase().contains(searchTerm.toLowerCase()))
        .toList();
    return state.copyWith(
      allNotes: allNotes,
      filteredNotes: filtered,
      searchTerm: searchTerm,
    );
  }
}
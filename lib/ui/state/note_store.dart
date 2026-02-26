import 'package:flutter/material.dart';

// Import ให้ถูก Path
import '../../data/repositories/note_repository.dart';
import '../../data/db/models/note.dart'; 

class NoteStore extends ChangeNotifier {
  final NoteRepository _repository;
  
  NoteStore(this._repository);

  // --- ตัวแปร State ต่างๆ ---
  bool _loading = false;
  bool get loading => _loading;

  List<Note> _notes = [];
  List<Note> get notes => _notes; // ตัวแปรเก็บรายการโน้ต (หน้า Home เรียกใช้ตัวนี้)

  String? _error;
  String? get error => _error; // ตัวแปรเก็บข้อความ Error

  // --- 1. ฟังก์ชันโหลดโน้ตทั้งหมด ---
  Future<void> loadNotes() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _notes = await _repository.getAllNotes();
    } catch (e) {
      _error = 'เกิดข้อผิดพลาดในการโหลดข้อมูล: $e';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // --- 2. ฟังก์ชันเพิ่มโน้ต ---
  Future<void> addNote({
    required String title,
    required String content,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final now = DateTime.now();
      final newNote = Note(
        title: title,
        content: content,
        createdAt: now,
        updatedAt: now,
      );
      
      await _repository.insertNote(newNote); 
      // โหลดข้อมูลใหม่หลังจากเพิ่มเสร็จ
      await loadNotes();
    } catch (e) {
      _error = 'เกิดข้อผิดพลาดในการเพิ่มข้อมูล: $e';
      _loading = false;
      notifyListeners();
    }
  }

  // --- 3. ฟังก์ชันแก้ไขโน้ต ---
  Future<void> editNote({
    required int id,
    required String title,
    required String content,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final existingNote = await _repository.getNoteById(id);
      if (existingNote == null) return;

      final updatedNote = Note(
        id: id,
        title: title,
        content: content,
        createdAt: existingNote.createdAt,
        updatedAt: DateTime.now(),
      );

      await _repository.updateNote(updatedNote);
      await loadNotes();
    } catch (e) {
      _error = 'เกิดข้อผิดพลาดในการแก้ไขข้อมูล: $e';
      _loading = false;
      notifyListeners();
    }
  }

  // --- 4. ฟังก์ชันลบโน้ต 1 รายการ ---
  Future<void> removeNote(int id) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.deleteNote(id);
      await loadNotes();
    } catch (e) {
      _error = 'เกิดข้อผิดพลาดในการลบข้อมูล: $e';
      _loading = false;
      notifyListeners();
    }
  }

  // --- 5. ฟังก์ชันลบโน้ตทั้งหมด ---
  Future<void> clearAll() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.deleteAll();
      await loadNotes();
    } catch (e) {
      _error = 'เกิดข้อผิดพลาดในการล้างข้อมูล: $e';
      _loading = false;
      notifyListeners();
    }
  }
}
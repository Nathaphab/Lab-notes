import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// เปลี่ยนมาใช้ Relative Import ให้หาไฟล์เจอง่ายๆ
import 'note_form_page.dart';
import 'state/note_store.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // แก้ไขวงเล็บและปีกกาที่เลื่อนให้ถูกต้อง
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NoteStore>().loadNotes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<NoteStore>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes (SQLite)'),
        actions: [
          IconButton(
            tooltip: 'ล้างทั้งหมด',
            onPressed: store.loading
                ? null
                : () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('ยืนยัน'),
                        content: const Text('ต้องการลบโน้ตทั้งหมดใช่ไหม?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('ยกเลิก'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('ลบ'),
                          ),
                        ],
                      ),
                    );
                    
                    // เลื่อนปีกกามาปิดตรงนี้ให้ถูกต้อง
                    if (!context.mounted) return;
                    if (ok == true) {
                      await context.read<NoteStore>().clearAll();
                    }
                  },
            icon: const Icon(Icons.delete_forever),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: store.loading
            ? null
            : () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    // แก้ไข _ ที่หลุดบรรทัด
                    builder: (_) => const NoteFormPage(),
                  ),
                );
                // แนะนำให้โหลดข้อมูลใหม่หลังจากกลับมาจากหน้าเพิ่มโน้ต
                if (context.mounted) {
                  context.read<NoteStore>().loadNotes();
                }
              },
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Column(
          children: [
            /* // 🚨 หมายเหตุ: ถ้าใน NoteStore ของคุณยังไม่ได้สร้างตัวแปร error
            // โค้ดส่วนนี้จะแดง ผมเลยคอมเมนต์ไว้ก่อน ถ้าคุณสร้างแล้วค่อยเอาคอมเมนต์ออกนะครับ
            if (store.error != null)
              MaterialBanner(
                content: Text(store.error!),
                actions: [
                  TextButton(
                    onPressed: () => context.read<NoteStore>().loadNotes(),
                    child: const Text('ลองใหม่'),
                  ),
                ],
              ), 
            */
            Expanded(
              child: store.loading
                  ? const Center(child: CircularProgressIndicator())
                  : store.notes.isEmpty
                      ? const Center(child: Text('ยังไม่มีโน้ต'))
                      : ListView.separated(
                          padding: const EdgeInsets.all(12),
                          itemCount: store.notes.length,
                          // แก้ไข _, __ ที่หลุดบรรทัด
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final n = store.notes[i];
                            return Card(
                              child: ListTile(
                                title: Text(
                                  n.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  n.content,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () =>
                                      context.read<NoteStore>().removeNote(n.id!),
                                ),
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      // แก้ไข _ ที่หลุดบรรทัด
                                      builder: (_) => NoteFormPage(
                                        noteId: n.id,
                                        initialTitle: n.title,
                                        initialContent: n.content,
                                      ),
                                    ),
                                  );
                                  // โหลดข้อมูลใหม่หลังจากกลับมาจากหน้าแก้ไข
                                  if (context.mounted) {
                                    context.read<NoteStore>().loadNotes();
                                  }
                                },
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
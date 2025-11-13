import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'weather.dart';
import 'special_feature.dart';

class DiaryApp extends StatefulWidget {
  const DiaryApp({super.key});

  @override
  State<DiaryApp> createState() => _DiaryAppState();
}

class _DiaryAppState extends State<DiaryApp> {
  int _currentIndex = 1;
  List<String> notes = [];

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DatabaseReference _realtimeDb = FirebaseDatabase.instance.ref();

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    try {
      // Firestore
      final query = await _firestore
          .collection('users')
          .doc(uid)
          .collection('notes')
          .orderBy('createdAt', descending: true)
          .get();

      setState(() {
        notes = query.docs.map((doc) => doc['content'] as String).toList();
      });
    } catch (e) {
      debugPrint('Error loading notes: $e');
    }
  }

  Future<void> addNote(String note) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    setState(() {
      notes.insert(0, note);
    });

    try {
      // Firestore
      await _firestore.collection('users').doc(uid).collection('notes').add({
        'content': note,
        'createdAt': DateTime.now(),
      });

      // Realtime Database
      await _realtimeDb.child('users').child(uid).child('notes').push().set({
        'content': note,
        'createdAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Error adding note: $e');
    }
  }

  Future<void> updateNote(int index, String newNote) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    setState(() {
      notes[index] = newNote;
    });

    try {
      // Firestore
      final query = await _firestore.collection('users').doc(uid).collection('notes').get();
      await query.docs[index].reference.update({'content': newNote});

      // Realtime Database
      final snapshot = await _realtimeDb.child('users').child(uid).child('notes').get();
      final keys = snapshot.children.map((e) => e.key!).toList();
      if (keys.length > index) {
        await _realtimeDb.child('users').child(uid).child('notes').child(keys[index]).update({'content': newNote});
      }
    } catch (e) {
      debugPrint('Error updating note: $e');
    }
  }

  Future<void> deleteNote(int index) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    setState(() {
      notes.removeAt(index);
    });

    try {
      // Firestore
      final query = await _firestore.collection('users').doc(uid).collection('notes').get();
      await query.docs[index].reference.delete();

      // Realtime Database
      final snapshot = await _realtimeDb.child('users').child(uid).child('notes').get();
      final keys = snapshot.children.map((e) => e.key!).toList();
      if (keys.length > index) {
        await _realtimeDb.child('users').child(uid).child('notes').child(keys[index]).remove();
      }
    } catch (e) {
      debugPrint('Error deleting note: $e');
    }
  }

  Future<bool> _showLogoutConfirmation() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Logout'),
            content: const Text('Are you sure you want to logout?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Yes'),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      const WeatherScreen(),
      DiaryScreen(
        notes: notes,
        onAddNote: addNote,
        onUpdateNote: updateNote,
        onDeleteNote: deleteNote,
      ),
      const SpecialFeatureScreen(),
      const Center(child: Icon(Icons.logout, size: 80)),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.cloud), label: 'Weather'),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Diary'),
          BottomNavigationBarItem(icon: Icon(Icons.class_), label: 'Special'),
          BottomNavigationBarItem(icon: Icon(Icons.logout), label: 'Logout'),
        ],
        onTap: (index) async {
          if (index == 3) {
            bool shouldLogout = await _showLogoutConfirmation();
            if (shouldLogout) {
              await _auth.signOut();
              Navigator.pop(context);
            }
          } else {
            setState(() => _currentIndex = index);
          }
        },
      ),
    );
  }
}

// ================= DiaryScreen & Notes UI =================
class DiaryScreen extends StatelessWidget {
  final List<String> notes;
  final Function(String) onAddNote;
  final Function(int, String) onUpdateNote;
  final Function(int) onDeleteNote;

  const DiaryScreen({
    super.key,
    required this.notes,
    required this.onAddNote,
    required this.onUpdateNote,
    required this.onDeleteNote,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final date = '${now.month.toString().padLeft(2,'0')}/${now.day.toString().padLeft(2,'0')}';

    return Scaffold(
      backgroundColor: Colors.blue[50],
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24,48,24,12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Diary', style: TextStyle(fontSize:28,fontWeight: FontWeight.bold)),
                Icon(Icons.save_alt,color:Colors.black,size:28),
              ],
            ),
            const SizedBox(height:10),
            const Text("This day's notes", style: TextStyle(fontSize:18)),
            const SizedBox(height:10),
            Image.asset('images/diary.jpg',height:160,width:double.infinity,fit:BoxFit.cover),
            const SizedBox(height:10),
            Text(date,style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
            const SizedBox(height:10),

            Expanded(
              child: notes.isEmpty
                ? const Center(child: Text("No notes yet. Tap + to add a new one!", style: TextStyle(color:Colors.black54,fontSize:16)))
                : ListView.builder(
                  itemCount: notes.length,
                  itemBuilder: (context,index){
                    final note = notes[index];
                    return Card(
                      color:Colors.blue[100],
                      shape:RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      margin: const EdgeInsets.only(bottom:12),
                      child: ListTile(
                        title: Text(note),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit,color:Colors.blueAccent),
                              onPressed: () {
                                Navigator.push(context, MaterialPageRoute(
                                  builder: (_) => EditNoteScreen(
                                    initialNote: note,
                                    onSave: (editedNote)=> onUpdateNote(index, editedNote),
                                  ),
                                ));
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete,color:Colors.redAccent),
                              onPressed: () {
                                showDialog(context: context, builder: (context)=> AlertDialog(
                                  title: const Text("Delete Note"),
                                  content: const Text("Are you sure you want to delete this note?"),
                                  actions: [
                                    TextButton(onPressed: ()=> Navigator.pop(context), child: const Text("Cancel")),
                                    ElevatedButton(
                                      onPressed: (){
                                        onDeleteNote(index);
                                        Navigator.pop(context);
                                      },
                                      style: ElevatedButton.styleFrom(backgroundColor:Colors.red),
                                      child: const Text("Delete"),
                                    )
                                  ],
                                ));
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: (){
          Navigator.push(context, MaterialPageRoute(builder: (_)=> AddNoteScreen(onSave: onAddNote)));
        },
        label: const Text('+ New note'),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }
}

// ================= Add/Edit Note Screens =================
class AddNoteScreen extends StatefulWidget {
  final Function(String) onSave;
  const AddNoteScreen({super.key, required this.onSave});
  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final TextEditingController controller = TextEditingController();
  void _saveNote(){
    final note = controller.text.trim();
    if(note.isNotEmpty){
      widget.onSave(note);
      Navigator.pop(context);
    }
  }
  @override
  Widget build(BuildContext context){
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(title: const Text("New Note"),backgroundColor: Colors.blue[50],foregroundColor: Colors.black87,elevation:0),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children:[
          TextField(controller: controller, maxLines:10, decoration: const InputDecoration(border: OutlineInputBorder(), hintText:'Type your new note here...')),
          const SizedBox(height:20),
          ElevatedButton(onPressed:_saveNote, child: const Text("Save")),
        ]),
      ),
    );
  }
}

class EditNoteScreen extends StatefulWidget {
  final String initialNote;
  final Function(String) onSave;
  const EditNoteScreen({super.key, required this.initialNote, required this.onSave});
  @override
  State<EditNoteScreen> createState()=> _EditNoteScreenState();
}

class _EditNoteScreenState extends State<EditNoteScreen>{
  late TextEditingController controller;
  @override
  void initState(){
    super.initState();
    controller = TextEditingController(text: widget.initialNote);
  }
  void _saveNote(){
    final updatedNote = controller.text.trim();
    if(updatedNote.isNotEmpty){
      widget.onSave(updatedNote);
      Navigator.pop(context);
    }
  }
  @override
  Widget build(BuildContext context){
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(title: const Text("Edit Note"), backgroundColor: Colors.blue[50], foregroundColor: Colors.black87, elevation:0),
      body: Padding(padding: const EdgeInsets.all(16.0), child: Column(children:[
        TextField(controller: controller, maxLines:10, decoration: const InputDecoration(border: OutlineInputBorder(), hintText:'Edit your note...')),
        const SizedBox(height:20),
        ElevatedButton(onPressed:_saveNote, child: const Text("Update")),
      ])),
    );
  }
}

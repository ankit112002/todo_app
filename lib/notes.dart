import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:todoapp/auth.dart';
import 'package:todoapp/profile.dart';
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  @override
  final supabase=Supabase.instance.client;
  late final Stream<List<Map<String,dynamic>>> _notesStream;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    final uid=supabase.auth.currentUser!.id;
    _notesStream=supabase.from("notes").stream(primaryKey: ['id']).eq("uid", uid).order("created_at") as Stream<List<Map<String, dynamic>>>;
  }
 Future<void> _addNoteDialog() async{
    final controller=TextEditingController();
    await showDialog(context: context, builder: (context) => SimpleDialog(
      title: Text("Add note"),
      contentPadding: EdgeInsets.all(16),
      children: [
        TextFormField(
          controller: controller,
          autocorrect: true,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_)=>Navigator.pop(context,controller.text),
          decoration: InputDecoration(
           hintText: "type your note",
            border: OutlineInputBorder(
              
            )

          ),
        ),
        SizedBox(
          height: 12,
        ),
        FilledButton(onPressed: ()=>Navigator.pop(context,controller.text), child: Text("Save"))
      ],
    ),).then((onValue) async{
      final body=(onValue as String?)?.trim();
      if(body == null || body.isEmpty)return ;;
      await supabase.from("notes").insert({
        "body":body,
        "uid":supabase.auth.currentUser!.id
      }

      );
    });
 }
  Future<void> _editNoteDialog(Map<String,dynamic> note) async{
    final controller=TextEditingController(
      text: note["body"]as String ?? ""
    );
    await showDialog(context: context, builder: (context) => SimpleDialog(
      title: Text("Add note"),
      contentPadding: EdgeInsets.all(16),
      children: [
        TextFormField(
          controller: controller,
          autocorrect: true,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_)=>Navigator.pop(context,controller.text),
          decoration: InputDecoration(
              hintText: "type your note",
              border: OutlineInputBorder(

              )

          ),
        ),
        SizedBox(
          height: 12,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FilledButton(onPressed: ()=>Navigator.pop(context), child: Text("Cancel")),
            FilledButton(onPressed: ()=>Navigator.pop(context,controller.text), child: Text("save"))

          ],
        )
      ],
    ),).then((onValue) async{
      final body=(onValue as String?)?.trim();
      if(body == null || body.isEmpty)return ;;
      await supabase.from("notes").update({
        "body":body,

      }

      ).eq("id", note["id"]);
    });
  }
  Future<void> _deleteNoteDialog(Map<String,dynamic> note) async{

    final confirmed=await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: Text("delete note"),
      content: Text("are you sure want to delete note"),
      actions: [
            TextButton(onPressed: ()=>Navigator.pop(context,false), child: Text("Cancel")),
            FilledButton(onPressed: ()=>Navigator.pop(context,true), child: Text("Delete"))

      ],
    ),);
    if(confirmed != true)return ;
    await supabase.from("notes").delete().eq("id", note["id"]);
  }
Future<void>_logout() async{
    await supabase.auth.signOut();
    if(!mounted)return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => AuthScreen(),), (route)=>false);

}


  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("My Notes"),
        actions: [
          IconButton(
            icon: Icon(Icons.account_circle),
            tooltip: "Profile",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfileScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: _logout,
          ),
        ],
      ),

      body: StreamBuilder<List<Map<String,dynamic>>>(
          stream: _notesStream, builder: (context, snapshot) {
            if(snapshot.hasError){
              return Center(
                child: Padding(padding: EdgeInsets.all(16),
                child:Text("error ${snapshot.error}") ,),
              );
            }
            if(!snapshot.hasData){
             return Center(
                child: CircularProgressIndicator(),
              );
            }
            final notes=snapshot.data!;
            if(notes.isEmpty){
              return Center(
                child: Text("no notes yet ,Please Enter the note"),
              );
            }
            return ListView.separated(itemBuilder: (context, index) {
              final note=notes[index];
              return ListTile(
                title: Text(note["body"].toString()),
                subtitle: Text(note["created_at"].toString()),
                trailing: Wrap(
                  spacing: 8,
                  children: [
                    IconButton(onPressed: ()=>_editNoteDialog(note), icon: Icon(Icons.edit)),
                    IconButton(onPressed: ()=>_deleteNoteDialog(note), icon: Icon(Icons.delete))
                  ],
                ),
              );
            },
                separatorBuilder: (_,_)=>const Divider(height: 1,),
                itemCount: notes.length);

          },),
      floatingActionButton: FloatingActionButton(onPressed: _addNoteDialog,child: Icon(Icons.add),),
    );
  }
}

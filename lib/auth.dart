import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:todoapp/notes.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  @override
  TextEditingController emailController = TextEditingController();
  TextEditingController passController = TextEditingController();
  bool isLogin = true;
  bool isLoading = false;
  final supabase = Supabase.instance.client;

  Future<void>submit() async{
    setState(() {
      isLoading=true;
    });
    try{
      if(isLogin){
        await supabase.auth.signInWithPassword(
          email: emailController.text.trim(),
          password: passController.text
        );
        if(!mounted)return;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => NotesScreen(),));
      }else{
        final AuthResponse res=await supabase.auth.signUp(
          email: emailController.text.trim(),
          password: passController.text
        );
        final String? userId=res.user?.id;
        if(userId != null){
          await supabase.from("users").insert({
          "user_id":userId,
            "email":emailController.text.trim(),
            "image_url":"",
          });
          setState(() {
            isLogin=true;
          });
        }


      }

    }on AuthException catch(e){
      print(e.message);
    }catch(e){
      print(e.toString());
    }finally{
      if(mounted){
        setState(() {
          isLoading=false;
        });
      }
    }
  }
  Widget build(BuildContext context) {
    final title = isLogin ? "Login" : "SignUp";
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: Text(title)),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: "Enter Email",
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 20),
                TextField(
                  controller: passController,
                  obscureText: true,
                  decoration: InputDecoration(
                    suffixIcon: Icon(Icons.visibility),
                    hintText: "Enter Password",
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 30),
                SizedBox(
                  height: 40,
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: isLoading ?null:submit,
                    child: isLoading
                        ? SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(title),
                  ),
                ),
                TextButton(onPressed: isLoading ?null : ()=> setState(
                  ()=>isLogin=!isLogin), child: Text(
                  isLogin ? "you don't have account ? Sign Up":
                      "Already hvae account ? login"
                ))
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;

// ========================================================================= MODELS =======================================================================
class Product {
  final String name;
  final double price;
  final double weight;
  Product({required this.name, required this.price, required this.weight});
  factory Product.fromMap(Map data) {
    return Product(
      name: data['name'], price: double.parse(data['price'].toString()), weight: double.parse(data['weight'].toString()),
    );
  }
}

class CartSummary with ChangeNotifier {
  double totalPrice = 0;
  double totalWeight = 0;
  void updateTotals(double price, double weight) {
    totalPrice = price;
    totalWeight = weight;
    notifyListeners();
  }
}

class AuthService{
  final _auth = FirebaseAuth.instance;
  Future<User?> createUserWithEmailAndPassword(
      String email,String password) async {
    try{
      final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      return cred.user;
    }catch(e) {
      print("something went wrong");
    }
    return null;
  }
  Future<User?> loginUserWithEmailAndPassword(
      String email,String password) async {
    try{
      final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
      return cred.user;
    }catch(e) {
      print("something went wrong");

    }
    return null;
  }
  Future<void> signout() async {
    try{
      await _auth.signOut();
    }catch(e){
      print("Something went wrong");
    }
  }
}

// ========================================================================== MAIN ==========================================================================
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}

// ====================================================================== SPLASH SCREEN ========================================================================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}
class _SplashScreenState extends State<SplashScreen> {

  void islogin(BuildContext context){
    final auth = FirebaseAuth.instance ;
    final user = auth.currentUser;
    if (user != null){
      Future.delayed(const Duration(seconds: 3), () {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage()));
      });
    }else{
      Future.delayed(const Duration(seconds: 3), () {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage()));
      });
    }
  }
  @override
  void initState() {
    super.initState();
    islogin(context);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFD1FD0F),
      body:Center(
      child :Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
            Icon(Icons.shopping_cart, size: 80,color: Colors.black),
            SizedBox(height: 20),
            Text("TrolleyX", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold,color: Colors.black,)),
            SizedBox(height: 20),
            CircularProgressIndicator(color: Colors.white),
        ],
      ),
      ),
    );
  }
}
//==========================================================================HELP PAGE===========================================================================
class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Help & Support",),
        backgroundColor: const Color(0xFFD1FD0F),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      backgroundColor: const Color(0xFFFFFFE5),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: const [
                  Icon(Icons.support_agent, size: 50),
                  SizedBox(width: 15),
                  Expanded(
                    child: Text("Welcome to Smart Trolley Help Center.\nFind answers and learn how to use the app.",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                  )
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildSection(icon: Icons.shopping_cart, title: "How to Use Smart Trolley",
            children: const [
              _HelpPoint("Login or Signup to your account"),
              _HelpPoint("Add products to trolley"),
              _HelpPoint("RFID automatically detects items"),
              _HelpPoint("Weight updates automatically"),
              _HelpPoint("Check total price and weight"),
              _HelpPoint("Press Done to view receipt"),
            ],
          ),
          _buildSection(icon: Icons.help_outline, title: "Frequently Asked Questions",
            children: const [
              _HelpPoint("Product not appearing? Check internet connection."),
              _HelpPoint("Weight mismatch? Reposition item properly."),
              _HelpPoint("App not updating? Restart the app."),
              _HelpPoint("Can't login? Use Forgot Password option."),
            ],
          ),
          _buildSection(icon: Icons.build, title: "Troubleshooting",
            children: const [
              _HelpPoint("Inform Store Technical Team to :"),
              _HelpPoint("Check ESP32 connection and WIFI\nCheck Firebase connection\nCheck RFID placement\nRestart app and trolley system"),
            ],
          ),
          _buildSection(icon: Icons.lock_outline, title: "Account Help",
            children: const [
              _HelpPoint("Use Forgot Password to reset password"),
              _HelpPoint("Logout from profile icon"),
              _HelpPoint("Create new account using Signup"),
            ],
          ),
          _buildSection(icon: Icons.warning_amber, title: "Safety Instructions",
            children: const [
              _HelpPoint("Do not overload the trolley"),
              _HelpPoint("Place items properly"),
              _HelpPoint("Handle trolley carefully"),
            ],
          ),
          _buildSection(icon: Icons.info_outline, title: "About This Project",
            children: const [
              _HelpPoint("Project: Smart Trolley System"),
              _HelpPoint("Technology: Flutter, Firebase, ESP32"),
              _HelpPoint("Features: RFID, Load Cell, Auto Billing"),
              _HelpPoint("Developer: Vinayak Kadam"),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: const [
                  Icon(Icons.contact_mail, size: 40),
                  SizedBox(height: 10),
                  Text("Need More Help?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 5),
                  Text("* Technical Team *"),
                  SizedBox(height: 5),
                  Text("📞 Phone: 816-986-7407"),
                  SizedBox(height: 10),
                  Text("📧 Email: support@smarttrolley.com"),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildSection({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ExpansionTile(
        leading: Icon(icon),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
        children: children,
      ),
    );
  }
}
class _HelpPoint extends StatelessWidget {
  final String text;
  const _HelpPoint(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

// ======================================================================= LOGIN PAGE ==========================================================================
class LoginPage extends StatefulWidget {
  @override
  State<LoginPage> createState() => _LoginPageState();
}
class _LoginPageState extends State<LoginPage>
{
  bool _isPasswordVisible = false;
  final AuthService auth = AuthService();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final DatabaseReference paymentRef = FirebaseDatabase.instance.ref("trolley1/paymentStatus");

  gotoHome1(BuildContext context) => Navigator.push(
    context,MaterialPageRoute(builder: (_) => HomePage()),
  );
  notification(BuildContext context) => ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Login Successfull")),
  );
  _login() async {
    await paymentRef.set("Pending");
    final user = await auth.loginUserWithEmailAndPassword(_email.text, _password.text);
    if (user != null) {
      print("User Login Successfully");
      gotoHome1(context);
      notification(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid email or password, try again !"), backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    super.dispose();
    _email.dispose();
    _password.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      appBar: AppBar(
        title: const Text("LOGIN ACCOUNT"),
        backgroundColor: const Color(0xFFD1FD0F),
        actions: [
          IconButton(
            icon: const Icon(Icons.live_help),
            tooltip: "About App",
            onPressed: () {
              Navigator.push(
                context, MaterialPageRoute(builder: (_) => const HelpPage())
              );
            },
          ),
        ],
      ),
      backgroundColor: const Color(0xFFFFFFE5),
      body:
      Padding(
        padding: const EdgeInsets.all(20),
    child: Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _email ,
              decoration: InputDecoration(
                  labelText: "Email", border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _password,
              obscureText: !_isPasswordVisible,
              decoration: InputDecoration(labelText: "Password",border: OutlineInputBorder(),suffixIcon: IconButton(
                  icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off,),
                  onPressed: () {
                    setState(() {_isPasswordVisible = !_isPasswordVisible;});
                  },
                ),
              ),
            ),
            const SizedBox(height: 15),
            Align(
              alignment: Alignment.bottomRight,
              child: TextButton(onPressed: (){
                Navigator.push(context,MaterialPageRoute(builder: (context) => ForgotPage()));
              }, child: Text('Forgot Password?')),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _login,
              child: const Text("LOGIN",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Don't have an account? "),
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => SignUpPage()),
                    );
                  },
                  child: const Text("Signup",
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
      ),
    );
  }
}

//======================================================================Forgot Password=========================================================================
class ForgotPage extends StatelessWidget{
  ForgotPage({super.key});
  final emailcontroller = TextEditingController();
  final auth=FirebaseAuth.instance;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFD1FD0F),
        title: Text('Forgot Password'),
      ),
      backgroundColor: const Color(0xFFFFFFE5),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child:Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
          Text("Find Your Account", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold,)),
        SizedBox(height: 10),
        Text(
          "Enter your email to recover or reset password of your account.", style: TextStyle(fontSize: 16)),
            SizedBox(height: 40),
            TextFormField(
              controller: emailcontroller,
              decoration: InputDecoration(labelText: "Email",border: OutlineInputBorder()
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
                onPressed: () {
                  auth.sendPasswordResetEmail(
                      email: emailcontroller.text.toString()).then((value){
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text("We have send you email to recover password, Please check Email.")));
                  }).onError((error, stackTrace){
                    Text(error.toString());
                  });
                }, child: Text('FORGOT',style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================================= SIGNUP PAGE ==================================================================
class SignUpPage extends StatefulWidget {
  @override
  State<SignUpPage> createState() => _SignUpPageState();
}
class _SignUpPageState extends State<SignUpPage>
{
  final _auth = AuthService();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final DatabaseReference paymentRef = FirebaseDatabase.instance.ref("trolley1/paymentStatus");

  _signup() async {
    await paymentRef.set("Pending");
    final user = await _auth.createUserWithEmailAndPassword(_email.text, _password.text);
    if(user != null){
      gotoHome(context);
      notification(context);
    }
  }
  gotoHome(BuildContext context) => Navigator.push(context,MaterialPageRoute(builder: (_) => HomePage()),);
  notification(BuildContext context) => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("SignUp Successfull")));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("SIGN UP"),
        backgroundColor: const Color(0xFFD1FD0F),
        actions: [
          IconButton(
            icon: const Icon(Icons.live_help),
            tooltip: "About App",
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpPage()));
            },
          ),
        ],
      ),
      backgroundColor: const Color(0xFFFFFFE5),
      body: Padding(
        padding: const EdgeInsets.all(20),
    child: Center(
    child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _name,
              decoration: InputDecoration(labelText: "Name", border: OutlineInputBorder()),
              
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _email,
              decoration: InputDecoration(labelText: "Email", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _password,
              decoration: InputDecoration(labelText: "Password", border: OutlineInputBorder()), obscureText: true,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _signup,
              child: const Text("Create Account"),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Already have an account? "),
                InkWell(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => LoginPage()),
                    );
                  },
                  child: const Text(
                    "Login",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
    ),),
      ),
    );
  }
}

// ======================================================================= HOME PAGE =========================================================================
class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage>
{
  final AuthService auth = AuthService();
  gotoLogin(BuildContext context) => Navigator.push(context,MaterialPageRoute(builder: (_) => LoginPage()),);
  notification1(BuildContext context) => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("User logout !")),);

  final DatabaseReference dbRef = FirebaseDatabase.instance.ref('trolley1/items');
  final DatabaseReference totalWeightRef = FirebaseDatabase.instance.ref("trolley1/TotalWeight");
  final DatabaseReference theftRef = FirebaseDatabase.instance.ref("trolley1/theftAlert");
  @override
  void initState(){
    super.initState();
    dbRef.onValue.listen((event){
    });
  }
  List<Map<dynamic, dynamic>> cartItems = [];

  void _showProfileMenu(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.account_circle, size: 80, color: Colors.grey),
              const SizedBox(height: 10),
              Text(
                user?.displayName ?? "User",
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 5),
              Text(
                user?.email ?? "",
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text("Logout"),
                onTap: () async {
                  await FirebaseAuth.instance.signOut();
                  Navigator.pop(context);
                  gotoLogin(context);
                  notification1(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.live_help, color: Colors.blue),
                title: const Text("Help & Support"),
                onTap: (){Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpPage()));
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _removeProduct(String key) async {
    try {
      await FirebaseDatabase.instance.ref("trolley1/items/$key").remove();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Product removed")),);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Failed to remove product")),);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("PRODUCTS"),
        backgroundColor: const Color(0xFFD1FD0F),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, size: 30),
            onPressed: () {
              _showProfileMenu(context);
            },
          ),
        ],
      ),
      backgroundColor:const Color(0xFFFFFFE5),
      body: Column(
        children :[
          Expanded(
            child: StreamBuilder<DatabaseEvent>(
              stream: dbRef.onValue,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return const Center(child: Text("Error loading data"));
                }
                if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
                  return const Center(child: Text("No data found"));
                }

                final Map<dynamic, dynamic> data = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
                final List<Map<dynamic, dynamic>> list = [];
                data.forEach((key, value) {
                  if (value is Map) {
                    final item = Map<dynamic, dynamic>.from(value);
                    item["firebaseKey"] = key;
                    list.add(item);
                  }
                });
                if (list.isEmpty) {
                  return const Center(child: Text("No products found"));
                }
                cartItems = list;
                double totalPrice = 0;
                double totalWeight = 0;
                for (var item in list) {
                  double price = double.tryParse(item["price"].toString()) ?? 0;
                  double weight = double.tryParse(item["weight"].toString()) ?? 0;
                  totalPrice += price;
                  totalWeight += weight;
                }

                return StreamBuilder<DatabaseEvent>(
                  stream: totalWeightRef.onValue,
                  builder: (context, weightSnapshot) {
                    double TW = 0;
                    if (weightSnapshot.hasData && weightSnapshot.data!.snapshot.value != null) {
                      TW = double.tryParse(weightSnapshot.data!.snapshot.value.toString()) ?? 0;
                    }
                    return Column(
                      children: [
                        Expanded(
                          child: ListView.builder(
                            itemCount: list.length,
                            itemBuilder: (context, index) {
                              final item = list[index];
                              return Card(
                                child: ListTile(
                                  title: Text(item["name"].toString(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),),
                                  subtitle: Text("weight : ${item["weight"]} kg"),
                                  trailing: Row(mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(icon: const Icon(Icons.remove_circle, color: Colors.lightBlueAccent),
                                        onPressed: () async {
                                          await _removeProduct(item["firebaseKey"]);
                                        },
                                      ),
                                      const SizedBox(width: 10),
                                      Text("₹${item["price"]}", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: const BoxDecoration(
                            color: Color(0xFFD1FD0F),
                            boxShadow: [BoxShadow(color: Colors.black12,
                                blurRadius: 5)
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text("Total:", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                                  Text("₹${totalPrice.toStringAsFixed(2)}", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),

                                ],
                              ),
                              Row(mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text("${TW.toStringAsFixed(2)} kg", style: const TextStyle(fontSize: 10)),
                                ],
                              ),
                              const SizedBox(height: 15),
                              SizedBox(
                                width: double.infinity,
                                child :ElevatedButton(
                                  onPressed: () async {
                                    double difference = (TW - totalWeight).abs();
                                    if (difference < 0.05) {
                                      await theftRef.set(false);
                                      Navigator.push(context,
                                        MaterialPageRoute(builder: (_) => PaymentPage(totalPrice: totalPrice,items: cartItems))
                                      );
                                    }else {
                                      await theftRef.set(true);
                                      showDialog(context: context,
                                        builder: (context) {
                                          return AlertDialog(
                                            title: const Text("⚠ Theft Alert"),
                                            content: const Text("Weight mismatch detected!\nPlease check trolley items."),
                                            actions: [
                                              ElevatedButton(
                                                onPressed: () {Navigator.pop(context);}, child: const Text("OK"),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    }
                                  },
                                  child: const Text("CHECKOUT", style: const TextStyle(fontWeight: FontWeight.bold,color: Colors.black)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                );
              }
            ),
          )
        ],
      ),
    );
  }
}

/* ===================================================================== PAYMENT PAGE ==================================================================== */
class PaymentPage extends StatefulWidget {
  final List<Map<dynamic, dynamic>> items;
  final double totalPrice;
  const PaymentPage({super.key, required this.totalPrice, required this.items,});


  @override
  State<PaymentPage> createState() => _PaymentPageState();
}
class _PaymentPageState extends State<PaymentPage> {

  final DatabaseReference paymentRef = FirebaseDatabase.instance.ref("trolley1/paymentStatus");

  Future<void> startUpiPayment(double amount) async {
    final Uri upiUri = Uri.parse(
        "upi://pay?"
            "pa=8169867407@fam"
            "&pn=Smart%20Trolley"
            "&tn=Shopping%20Payment"
            "&am=${amount.toStringAsFixed(2)}"
            "&cu=INR"
    );
    if (await canLaunchUrl(upiUri)) {
      await launchUrl(upiUri, mode: LaunchMode.externalApplication);
    } else {
      print("No UPI app found");
    }
  }

  void _confirmPayment(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Confirm Payment"),
          content: const Text("Have you completed the payment?"),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("No"),
            ),
            ElevatedButton(
              onPressed: () async {
                await paymentRef.set("Success");
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReceiptPage(
                      totalPrice: widget.totalPrice,
                      items: widget.items,
                    ),
                  ),
                );
              },
              child: const Text("Yes, Paid"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("PAYMENT"),
        backgroundColor: const Color(0xFFD1FD0F),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            "assets/payment.png",
            fit: BoxFit.cover,
          ),
          Container(
            color: Colors.black.withOpacity(0.2),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 100),
                Text(
                  "Amount: ₹ ${widget.totalPrice.toStringAsFixed(2)}",
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),
                QrImageView(
                  data: "upi://pay?pa=8169867407@fam&am=${widget.totalPrice}",
                  size: 230,
                  backgroundColor: Colors.white,
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () => startUpiPayment(widget.totalPrice),
                  icon: const Icon(Icons.account_balance_wallet,color: Colors.lightBlueAccent),
                  label: const Text("PAY VIA UPI",style:TextStyle(fontWeight: FontWeight.bold,color: Colors.black),),
                ),
                const SizedBox(height: 10),

                ElevatedButton(
                  onPressed: () {_confirmPayment(context);},
                  child: const Text("PAYMENT DONE"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* ====================================================================== RECEIPT PAGE =================================================================== */
class ReceiptPage extends StatelessWidget {
  final List<Map<dynamic, dynamic>> items;
  final double totalPrice;
  ReceiptPage({super.key, required this.totalPrice,required this.items});
  final DatabaseReference paymentRef = FirebaseDatabase.instance.ref("trolley1/paymentStatus");

  @override
  Widget build(BuildContext context) {

    Future<void> _generateAndSavePDF(BuildContext context) async {
      final pdf = pw.Document();
      DateTime now = DateTime.now();
      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text("SMART TROLLEY RECEIPT",
                    style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 10),
                pw.Text("Date: ${now.toString().split(" ")[0]}"),
                pw.Text("Time: ${now.hour}:${now.minute}"),
                pw.Divider(),
                pw.Column(
                  children: items.map((item) {
                    return pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(item["name"]),
                        pw.Text("₹${item["price"]}"),
                      ],
                    );
                  }).toList(),
                ),
                pw.Divider(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text("Total",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text("₹${totalPrice.toStringAsFixed(2)}"),
                  ],
                ),
                pw.SizedBox(height: 10),
                pw.Text("Thank You! Visit Again.",
                    style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              ],
            );
          },
        ),
      );

      // ✅ Correct storage method
      final directory = await getExternalStorageDirectory();

      final file = File(
        "${directory!.path}/Receipt_${now.millisecondsSinceEpoch}.pdf",
      );

      await file.writeAsBytes(await pdf.save());

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Receipt saved successfully")),
      );
    }
    DateTime now = DateTime.now();
    String date = now.toString().split(" ")[0];
    String time = "${now.hour.toString().padLeft(2, '0')}:""${now.minute.toString().padLeft(2, '0')}";
    return Scaffold(
      appBar: AppBar(title: const Text("ORDER RECEIPT"), automaticallyImplyLeading: false, backgroundColor:const Color(0xFFD1FD0F)),
      backgroundColor:const Color(0xFFFFFFE5),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Order Successful!", style: TextStyle(fontSize: 24,fontWeight: FontWeight.bold, color: Colors.green)),
            const SizedBox(height: 20),
            const Text("Order Summary", style: TextStyle(fontSize: 18,color: Colors.purple, fontWeight: FontWeight.bold)),
            Text("DATE: $date"), Text("TIME: $time"),
            const Divider(),
            Expanded(
              child: Card(
                child :ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return ListTile(
                      title: Text(item["name"]),
                      trailing: Text("₹${item["price"]}"),
                      subtitle: Text("Weight: ${item["weight"]} kg"),
                    );
                  },
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Total:", style: TextStyle(fontSize: 22,color: Colors.red, fontWeight: FontWeight.bold)),
                Text("₹${totalPrice.toStringAsFixed(2)}", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () async {
                await _generateAndSavePDF(context);
                await paymentRef.set("Pending");
              },
              icon: const Icon(Icons.print),
              label: const Text("Print Receipt"),
            ),
          ],
        ),
      ),
    );
  }
}

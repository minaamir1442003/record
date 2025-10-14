import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:carousel_slider/carousel_slider.dart' hide CarouselController;

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final ImagePicker picker = ImagePicker();
  final record = AudioRecorder();
  final player = AudioPlayer();

  bool isRecording = false;
  bool imagePicked = false;
  bool videoPicked = false;
  bool filePicked = false;
  bool audioRecorded = false;

  // 📌 المتغيرات
  String? imagePath;
  String? videoPath;
  String? filePath;
  String? audioPath;

  // ============= 🖼️ اختيار صورة =============
  Future<void> _pickImage() async {
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);
    if (photo != null) {
      setState(() {
        imagePicked = true;
        imagePath = photo.path;
      });
      _showSnack("📸 تم التقاط صورة: ${photo.path}");
    }
  }

  // ============= 🎥 تسجيل فيديو =============
  Future<void> _pickVideo() async {
    final XFile? video = await picker.pickVideo(source: ImageSource.camera);
    if (video != null) {
      setState(() {
        videoPicked = true;
        videoPath = video.path;
      });
      _showSnack("🎥 تم تسجيل فيديو: ${video.path}");
    }
  }

  // ============= 🎤 تسجيل صوت =============
  Future<void> _toggleRecord() async {
    if (await record.hasPermission()) {
      if (!isRecording) {
        final dir = await getApplicationDocumentsDirectory();
        audioPath =
            "${dir.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a";

        // بدء التسجيل
        await record.start(
          RecordConfig(encoder: AudioEncoder.aacLc),
          path: audioPath!,
        );

        setState(() {
          isRecording = true;
          audioRecorded = false;
        });
      } else {
        await record.stop();
        setState(() {
          isRecording = false;
          audioRecorded = true;
        });
        _showSnack("✅ تم إيقاف التسجيل وحفظ الملف");
      }
    }
  }

  // ============= 📂 اختيار ملف =============
  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null) {
      File file = File(result.files.single.path!);
      setState(() {
        filePicked = true;
        filePath = file.path;
      });
      _showSnack("📂 تم اختيار ملف: ${file.path}");
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  final List<Map<String, String>> bannerAds = [
    {
      'image':
          'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80',
      'url': 'https://www.almasryalyoum.com/',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=1200&q=80',
      'url': 'https://www.skynewsarabia.com/',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=1200&q=80',
      'url': 'https://www.bbc.com/arabic',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1526778548025-fa2f459cd5c1?auto=format&fit=crop&w=1200&q=80',
      'url': 'https://nabd.com/',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1528909514045-2fa4ac7a08ba?auto=format&fit=crop&w=1200&q=80',
      'url': 'https://www.alarabiya.net/latest-news',
    },
  ];

  int _currentBanner = 0;

  Future<void> _openLink(String url) async {
    final Uri uri = Uri.parse(url);

    try {
      final fixedUri = uri.hasScheme ? uri : Uri.parse("https://$url");

      final bool launched = await launchUrl(
        fixedUri,
        mode: LaunchMode.inAppWebView,
        webViewConfiguration: const WebViewConfiguration(
          enableJavaScript: true,
        ),
      );

      if (!launched) {
        await launchUrl(fixedUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('⚠️ خطأ أثناء فتح الرابط: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text("Egaby App"),
        centerTitle: true,
      ),
      drawer: Drawer(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(25),
            bottomRight: Radius.circular(25),
          ),
        ),
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              accountName: const Text(
                "Mina Amir",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              accountEmail: const Text("minaamir@example.com"),
              currentAccountPicture: const CircleAvatar(
              
              ),
            ),

            const ListTile(
              leading: Icon(Icons.home, color: Colors.blue),
              title: Text("Home"),
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                "Log Out",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("🚪 Logged out (demo only)")),
                );
                Navigator.pop(context); 
              },
            ),

            const Spacer(),

            const Padding(
              padding: EdgeInsets.only(bottom: 15.0),
              child: Text(
                "Egaby App v1.0",
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  padding: const EdgeInsets.only(top: 0, bottom: 12),
                  children: [
                    CardCustom(
                      backColor: imagePicked ? Colors.blueAccent : Colors.blue,
                      iconUse: Icons.camera_alt,
                      txt: "كاميرا",
                      fun: _pickImage,
                    ),
                    CardCustom(
                      backColor:
                          videoPicked ? Colors.greenAccent : Colors.green,
                      iconUse: Icons.videocam,
                      txt: "فيديو",
                      fun: _pickVideo,
                    ),
                    CardCustom(
                      backColor:
                          isRecording
                              ? Colors.red
                              : (audioRecorded
                                  ? Colors.orangeAccent
                                  : Colors.orange),
                      iconUse: Icons.mic,
                      txt: isRecording ? "إيقاف تسجيل" : "تسجيل صوت",
                      fun: _toggleRecord,
                    ),
                    CardCustom(
                      backColor: filePicked ? Colors.pinkAccent : Colors.pink,
                      iconUse: Icons.file_upload,
                      txt: "رفع ملف",
                      fun: _pickFile,
                    ),
                  ],
                ),
              ),

              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Stack(
                  children: [
                    CarouselSlider(
                      items:
                          bannerAds.map((banner) {
                            return GestureDetector(
                              onTap: () => _openLink(banner['url']!),
                              child: Container(
                                width: MediaQuery.of(context).size.width,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 5.0,
                                ),
                                height: 200,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                  color: Colors.grey[200],
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.network(
                                    banner['image']!,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                    loadingBuilder: (context, child, progress) {
                                      if (progress == null) return child;
                                      return Center(
                                        child: CircularProgressIndicator(
                                          value:
                                              progress.expectedTotalBytes !=
                                                      null
                                                  ? progress
                                                          .cumulativeBytesLoaded /
                                                      progress
                                                          .expectedTotalBytes!
                                                  : null,
                                        ),
                                      );
                                    },
                                    errorBuilder:
                                        (context, error, stack) => Container(
                                          color: Colors.grey[300],
                                          child: const Center(
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.broken_image,
                                                  size: 50,
                                                  color: Colors.grey,
                                                ),
                                                SizedBox(height: 8),
                                                Text('خطأ في تحميل الصورة'),
                                              ],
                                            ),
                                          ),
                                        ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                      options: CarouselOptions(
                        height: 200,
                        autoPlay: true,
                        enlargeCenterPage: true,
                        viewportFraction: 0.9,
                        aspectRatio: 16 / 9,
                        autoPlayInterval: const Duration(seconds: 4),
                        autoPlayAnimationDuration: const Duration(
                          milliseconds: 800,
                        ),
                        pauseAutoPlayOnTouch: true,
                        onPageChanged: (index, reason) {
                          setState(() {
                            _currentBanner = index;
                          });
                        },
                      ),
                    ),
                    Positioned(
                      bottom: 30,
                      left: 160,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children:
                            bannerAds.asMap().entries.map((entry) {
                              int idx = entry.key;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: _currentBanner == idx ? 20 : 8,
                                height: 8,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color:
                                      _currentBanner == idx
                                          ? Colors.blue
                                          : Colors.grey[300],
                                ),
                              );
                            }).toList(),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class CardCustom extends StatelessWidget {
  final IconData iconUse;
  final String txt;
  final GestureTapCallback fun;
  final Color backColor;

  const CardCustom({
    super.key,
    required this.iconUse,
    required this.txt,
    required this.fun,
    required this.backColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 5,
      shadowColor: backColor.withOpacity(0.5),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: fun,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [backColor.withOpacity(0.8), backColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(iconUse, size: 40, color: Colors.white),
              const SizedBox(height: 12),
              Text(
                txt,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

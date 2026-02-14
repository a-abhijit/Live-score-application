import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<FootballMatch> _matchList = [];

  // @override
  // void initState() {
  //   // TODO: implement initState
  //   super.initState();
  //   _getFootballScores();
  //   FirebaseFirestore.instance
  //       .collection('___ping')
  //       .add({'ok': true})
  //       .then((_) => debugPrint('✅ CONNECTED TO FIREBASE'))
  //       .catchError((e) => debugPrint('❌ NOT CONNECTED: $e'));
  //
  // }
  //
  // Future<void> _getFootballScores() async {
  //   _matchList.clear();
  //   final snapshots = await FirebaseFirestore.instance
  //       .collection('football')
  //       .get();
  //
  //   for (QueryDocumentSnapshot<Map<String, dynamic>> doc in snapshots.docs) {
  //     _matchList.add(FootballMatch(
  //         id: doc.id,
  //         team1: doc.get('team1'),
  //         team1_score: doc.get('team1_score'),
  //         team2: doc.get('team2'),
  //         team2_score: doc.get('team2_score'),
  //         running: doc.get('is_running'),
  //         winner: doc.get("winner_team")));
  //   }
  //   setState(() {
  //
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black38,
        title: Center(child: Text("Firebase")),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('football').snapshots(),
        builder: (context, snapshots) {
          if (snapshots.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshots.hasError) {
            return Text(snapshots.error.toString());
          } else if (snapshots.hasData) {
            _matchList.clear();
            for (QueryDocumentSnapshot<Map<String, dynamic>> doc
                in snapshots.data!.docs) {
              _matchList.add(
                FootballMatch(
                  id: doc.id,
                  team1: doc.get('team1'),
                  team1_score: doc.get('team1_score'),
                  team2: doc.get('team2'),
                  team2_score: doc.get('team2_score'),
                  running: doc.get('is_running'),
                  winner: doc.get("winner_team"),
                ),
              );
            }
            return ListView.builder(
              itemCount: _matchList.length,
              itemBuilder: (context, index) {
                final footIndx = _matchList[index];
                return ListTile(
                  title: Text("${footIndx.team1} vs ${footIndx.team2}"),
                  leading: CircleAvatar(
                    backgroundColor: footIndx.running
                        ? Colors.green
                        : Colors.red,
                    radius: 8,
                  ),
                  trailing: Text(
                    "${footIndx.team1_score}-${footIndx.team2_score}",
                  ),
                  subtitle: Text("Winner: ${footIndx.winner}"),
                );
              },
            );
          }
          return SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          FirebaseFirestore.instance
              .collection('football')
              .doc('USA Vs UK')
              .set({
                'team1': "USA",
                'team2': "UK",
                'team1_score': 4,
                'team2_score': 9,
                'is_running': true,
                'winner_team': "USA",
              });
        },
        child: Icon(Icons.add),
      ),
    );
  }
}

class FootballMatch {
  final String id;
  final String team1;
  final int team1_score;
  final String team2;
  final int team2_score;
  final bool running;
  final String winner;

  FootballMatch({
    required this.id,
    required this.team1,
    required this.team1_score,
    required this.team2,
    required this.team2_score,
    required this.running,
    required this.winner,
  });
}

import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:myplaces/detailpage.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late double screenWidth, screenHeight;
  List<dynamic> placeList = [];
  String status = "Places Loading...";
  bool loading = true;
  bool error = false;
  String errorMsg = '';

  @override
  void initState() {
    super.initState();
    fetchPlaces();
  }

  @override
  Widget build(BuildContext context) {
    screenHeight = MediaQuery.of(context).size.height;
    screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600) {
      screenWidth = 600;
    }
    return Scaffold(
      appBar: AppBar(
        title: Text('MALAYSIA'),
        actions: [
          if (error)
            IconButton(
              onPressed: fetchPlaces,
              icon: Icon(Icons.refresh),
              tooltip: 'Refresh',
            ),
        ],
      ),
      body: Center(
        child: SizedBox(
          width: screenWidth,
          child: Column(
            children: [
              Text('Malaysia Places'),
              placeList.isEmpty
                  ? SizedBox(height: 100, child: Center(child: Text(status)))
                  : Expanded(
                      child: ListView.builder(
                        itemCount: placeList.length,
                        itemBuilder: (context, index) {
                          String name = placeList[index]['name'] ?? '';
                          String state = placeList[index]['state'] ?? '';
                          String imageUrl = placeList[index]['image_url'] ?? '';

                          double rating = 0.0;
                          try {
                            rating = (placeList[index]['rating'] as num)
                                .toDouble();
                          } catch (e) {
                            rating = 0.0;
                          }

                          return Container(
                            height: 140,
                            margin: EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 16,
                            ),
                            child: Card(
                              elevation: 4,
                              shadowColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => PlaceDetailPage(
                                        place: placeList[index],
                                      ),
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 100,
                                        height: 100,
                                        padding: EdgeInsets.all(4),
                                        child: ClipRRect(
                                          child: Image.network(
                                            imageUrl,
                                            width: 100,
                                            height: 100,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                                  return Image.asset(
                                                    'assets/images/blurImage.png',
                                                    width: double.infinity,
                                                    height: double.infinity,
                                                    fit: BoxFit.cover,
                                                  );
                                                },
                                            loadingBuilder:
                                                (
                                                  context,
                                                  child,
                                                  loadingProgress,
                                                ) {
                                                  if (loadingProgress == null)
                                                    return child;
                                                  return Center(
                                                    child:
                                                        CircularProgressIndicator(),
                                                  );
                                                },
                                          ),
                                        ),
                                      ),

                                      SizedBox(width: 16),

                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(name, maxLines: 2),
                                                SizedBox(height: 4),
                                                Text(state),
                                                SizedBox(height: 2),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),

                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Icon(
                                            Icons.star,
                                            color: Colors.yellow,
                                            size: 16,
                                          ),
                                          SizedBox(width: 4),
                                          Text(rating.toStringAsFixed(1)),
                                        ],
                                      ),

                                      Container(
                                        padding: EdgeInsets.all(6),
                                        child: Icon(
                                          Icons.arrow_forward_ios,
                                          size: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  void fetchPlaces() async{
    setState(() {
      status = "Places Fetching...";
      loading = true;
      error = false;
      errorMsg = '';
    });

    try {
      await http
          .get(
            Uri.parse(
              'https://slumberjer.com/teaching/a251/locations.php?state=&category=&name=',
            ),
          ).timeout(Duration(seconds: 15),onTimeout: () {
            throw TimeoutException('The request timed out.Please Check your Internet Connection.');
          },)
          .then((response) {
            if (response.statusCode == 200) {
              var data = response.body;
              placeList = [];
              placeList = json.decode(data);
              log(placeList.length.toString());
              setState(() {});
            } else {
              status = "Failed to load places. Please try again later.";
              setState(() {});
            }
          });
    } on SocketException catch (e) {
      errorMsg = 'No Internet Connection: Please check your Internet Connection...';
      error = true;
      placeList = [];
      log('ClientException: $e');
    } on Exception catch (e) {
      errorMsg = 'Unexpected error is occurred: ${e.toString()}';
      error = true;
      placeList = [];
      log('Exception: $e');
    }
  }
}

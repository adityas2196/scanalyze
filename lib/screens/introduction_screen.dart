
import 'package:flutter/material.dart';
import 'package:scanalyze/navscreen.dart';
import 'package:scanalyze/widgets/introduction_screen_widget.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class IntroductionScreen extends StatefulWidget {
  const IntroductionScreen({super.key});

  @override
  State<IntroductionScreen> createState() => _IntroductionScreenState();
}

class _IntroductionScreenState extends State<IntroductionScreen> {

  PageController introductionScreenController = PageController();

  List<String> screenTitles = [
    'Simple way to scan',
    'Organized is easy with NLP',
    'Safe and Secure',
  ];
  List<String> screenImageUrls = [
    'assets/intro1.png',
    'assets/intro2.png',
    'assets/intro3.png',

  ];
  List<String> screenSubTitles = [
    'Finish will turn your phone into portable amazing Scanner!',
    'Well organised and categorised with NLP and advanced search.',
    "We believe privacy is a Right. we won't sell your data",
  ];

  int currentPageIndex = 0;


  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: PageView.builder(
        controller: introductionScreenController,
        itemCount: screenTitles.length,
        clipBehavior: Clip.antiAlias,
        physics: NeverScrollableScrollPhysics(),
        itemBuilder: (BuildContext context, int index) {
          return TweenAnimationBuilder(
            tween: Tween(
              begin: 0,
              end: 1,
            ),
            duration: Duration(
              milliseconds: 0,
            ),
            curve: Curves.easeIn,
            builder: (BuildContext context, Object? value, Widget? child) {
              return IntroductionScreenWidget(
                screenImageUrl: screenImageUrls[index],
                screenTitle: screenTitles[index],
                screenSubTitle: screenSubTitles[index],
              );
            },
          );
        },
        onPageChanged: (pageIndex){

          currentPageIndex = pageIndex;

          print(currentPageIndex);
        },
      ),

      bottomSheet: Container(
        height: 80,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.zero
        ),
        padding: EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [

            Expanded(
              flex: 1,
              child: Container(

                alignment: Alignment.center,
                child: SmoothPageIndicator(
                  controller: introductionScreenController,
                  count: 3,
                  axisDirection: Axis.horizontal,
                  effect:  WormEffect(
                      spacing: 8.0,
                      radius: 10.0,
                      dotWidth: 16.0,
                      dotHeight: 16.0,
                      paintStyle: PaintingStyle.stroke,
                      strokeWidth: 1.5,
                      dotColor: Colors.grey,
                      activeDotColor: Colors.indigo
                  ),
                ),
              ),
            ),
            
            Expanded(
              flex: 1,
              child: ElevatedButton(
                onPressed: currentPageIndex == 2 ? (){
                  Navigator.push(context, MaterialPageRoute(builder: (context)=> NavScreen()));
                  }: (){
                  setState(() {
                    currentPageIndex++;
                  });
                  introductionScreenController.nextPage(duration: Duration(microseconds: 800), curve: Curves.easeIn);
                },
                child:currentPageIndex == 2 ? Text('Get Started'): Text('Next') ,
              ),
            )
          ],
        ),
      ),
    );
  }
}

import 'package:nudge/common/common_event_card.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/home/presentation/screens/widgets/event_card.dart';
import 'package:nudge/features/home/presentation/screens/widgets/title_widget.dart';
import 'package:nudge/features/profile/presentation/controllers/profile_controller.dart';
import 'package:nudge/features/events/presentation/screens/event_details_screen.dart';

class EventTabScreen extends StatefulWidget {
  const EventTabScreen({super.key});

  @override
  State<EventTabScreen> createState() => _EventTabScreenState();
}

class _EventTabScreenState extends State<EventTabScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profileController = Get.find<ProfileController>();
      profileController.loadEvents();
    });
  }

  // Helper methods to extract date parts safely
  String _extractDay(String dateString) {
    try {
      // Handle different date formats
      if (dateString.contains(',')) {
        // Format: "Wed, Apr 28"
        final parts = dateString.split(',');
        if (parts.length > 1) {
          final dayPart = parts[1].trim().split(' ');
          if (dayPart.isNotEmpty) {
            return dayPart.last;
          }
        }
      }
      // Fallback: try to extract numbers
      final numbers = RegExp(r'\d+').allMatches(dateString);
      if (numbers.isNotEmpty) {
        return numbers.first.group(0) ?? '1';
      }
      return '1';
    } catch (e) {
      return '1';
    }
  }

  String _extractMonth(String dateString) {
    try {
      // Handle different date formats
      if (dateString.contains(',')) {
        // Format: "Wed, Apr 28"
        final parts = dateString.split(',');
        if (parts.length > 1) {
          final monthPart = parts[1].trim().split(' ');
          if (monthPart.length > 1) {
            return monthPart.first.substring(0, 3).toUpperCase();
          }
        }
      }
      // Fallback: extract first 3 letters
      final letters = dateString.replaceAll(RegExp(r'[^a-zA-Z]'), '');
      if (letters.length >= 3) {
        return letters.substring(0, 3).toUpperCase();
      }
      return 'NOV';
    } catch (e) {
      return 'NOV';
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileController = Get.find<ProfileController>();

    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height,
        ),
        child: Column(
          children: [
            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.only(left: 18.0),
              child: TitleWidget(leadingtitle: 'My Events', ontap: () {}),
            ),
            SizedBox(
              height: 300,
              width: double.infinity,
              child: Obx(() {
                final events = profileController.events;
                
                if (events.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.event_note,
                          size: 60,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No events yet',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                
                return ListView.builder(
                  padding: EdgeInsets.only(bottom: 12),
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  itemCount: events.length,
                  itemBuilder: (context, index) {
                    final event = events[index];
                    final card = EventCard(
                      image: event.imagePath,
                      title: event.title,
                      imageList: [
                        'https://images.unsplash.com/photo-1593642532842-98d0fd5ebc1a?ixid=MXwxMjA3fDF8MHxwaG90by1wYWdlfHx8fGVufDB8fHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=2250&q=80',
                        'https://images.unsplash.com/photo-1612594305265-86300a9a5b5b?ixid=MXwxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=1000&q=80',
                      ],
                      location: event.location,
                      date: _extractDay(event.date),
                      month: _extractMonth(event.date),
                      onTap: () => Get.to(() => EventDetailsScreen(event: event)),
                    );
                    return index == 0
                        ? Padding(
                          padding: const EdgeInsets.only(left: 18.0),
                          child: card,
                        )
                        : card;
                  },
                );
              }),
            ),

            Padding(
              padding: const EdgeInsets.only(left: 18.0),
              child: TitleWidget(
                leadingtitle: 'Events Around You',
                ontap: () {},
              ),
            ),
            Container(
              color: AppColors.transparent,
              margin: EdgeInsets.only(bottom: 20),
              height: 110,
              width: double.infinity,
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                scrollDirection: Axis.horizontal,
                itemCount: profileController.events.length,
                itemBuilder: (context, index) {
                  final event = profileController.events[index];
                  final card = CommonEventCard(
                    event: event,
                    width: 329,
                    topSpacing: 4,
                  );
                  return index == 0
                      ? Padding(
                        padding: const EdgeInsets.only(left: 18.0, right: 8.0),
                        child: card,
                      )
                      : Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: card,
                      );
                },
              ),
            ),
            //SizedBox(height: 10),
            // Padding(
            //   padding: const EdgeInsets.only(left: 18.0),
            //   child: TitleWidget(
            //     leadingtitle: 'Recommended For You',
            //     ontap: () {},
            //   ),
            // ),
            // SizedBox(
            //   height: 110,
            //   width: double.infinity,
            //   child: ListView.builder(
            //     padding: EdgeInsets.zero,
            //     shrinkWrap: true,
            //     scrollDirection: Axis.horizontal,
            //     itemCount: profileController.events.length,
            //     itemBuilder: (context, index) {
            //       final event = profileController.events[index];
            //       final card = CommonEventCard(
            //         event: event,
            //         width: 329,
            //         topSpacing: 4,
            //       );
            //       return index == 0
            //           ? Padding(
            //             padding: const EdgeInsets.only(left: 18.0, right: 13.0),
            //             child: card,
            //           )
            //           : Padding(
            //             padding: const EdgeInsets.only(right: 13.0),
            //             child: card,
            //           );
            //     },
            //   ),
            // ),
            SizedBox(height: 10),
            // Padding(
            //   padding: const EdgeInsets.only(left: 18.0),
            //   child: TitleWidget(
            //     leadingtitle: 'Upcoming Events',
            //     ontap: () {
            //       FavouriteEventsInitializer.initialize();
            //       Get.toNamed(AppRoutes.favoriteEvent);
            //     },
            //   ),
            // ),
            // SizedBox(
            //   height: 300,
            //   width: double.infinity,
            //   // margin: EdgeInsets.only(bottom: 10),
            //   child: ListView.builder(
            //     padding: EdgeInsets.only(bottom: 12),
            //     shrinkWrap: true,
            //     scrollDirection: Axis.horizontal,
            //     itemCount: 10,
            //     itemBuilder: (context, index) {
            //       final card = EventCard(
            //         onTap: () => Get.toNamed(AppRoutes.eventDetails),
            //         image: 'assets/images/upcoming_event_sample.png',
            //         title: 'Speed Connections Br..',
            //         imageList: [
            //           'https://images.unsplash.com/photo-1593642532842-98d0fd5ebc1a?ixid=MXwxMjA3fDF8MHxwaG90by1wYWdlfHx8fGVufDB8fHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=2250&q=80',
            //           'https://images.unsplash.com/photo-1612594305265-86300a9a5b5b?ixid=MXwxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=1000&q=80',
            //           'https://images.unsplash.com/photo-1612626256634-991e6e977fc1?ixid=MXwxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=1712&q=80',
            //           'https://images.unsplash.com/photo-1593642702749-b7d2a804fbcf?ixid=MXwxMjA3fDF8MHxwaG90by1wYWdlfHx8fGVufDB8fHw%3D&ixlib=rb-1.2.1&auto=format&fit=crop&w=1400&q=80',
            //         ],
            //         location: '36 Dream Lane, Brisbane',
            //         date: '10',
            //         month: 'FEB',
            //       );
            //       return index == 0
            //           ? Padding(
            //             padding: const EdgeInsets.only(left: 18.0),
            //             child: card,
            //           )
            //           : card;
            //     },
            //   ),
            // ),
            SizedBox(height: 140),
          ],
        ),
      ),
    );
  }
}

import 'models.dart';

/// Demo meetings, same content as the approved prototype. Dates are relative
/// to "now" so the "This week / Last week" groups always make sense.
List<Meeting> sampleMeetings(DateTime now) {
  DateTime ago(int days, int hour, int minute) {
    final d = DateTime(now.year, now.month, now.day).subtract(Duration(days: days));
    return DateTime(d.year, d.month, d.day, hour, minute);
  }

  return [
    Meeting(
      id: 'client',
      title: 'Client call: launch dates',
      date: ago(1, 14, 30),
      durationSec: 2520,
      cassette: Cassette.tomato,
      summary:
          'The beta launch moves to 12 January so the payment flow can be tested properly. The client accepted the new date and asked for a short progress demo every Friday until launch.',
      decisions: const [
        Decision('Beta launch moves to 12 January', start: 845),
        Decision('Progress demo every Friday until launch', start: 854),
        Decision('Support training moves to the week of 4 January', start: 862),
      ],
      tasks: const [
        TaskItem(text: 'Send the updated planning to the client', owner: 'Amira', due: 'Tomorrow', start: 874),
        TaskItem(text: 'Run a second round of payment tests', owner: 'Karim', due: '29 Dec', start: 835),
        TaskItem(text: 'Book the support training sessions', owner: 'Sonia', due: '31 Dec', start: 862),
        TaskItem(text: 'Share final screenshots with marketing', owner: 'Youssef', due: 'Done', done: true),
      ],
      transcript: const [
        Segment(820, 'Can we still make the first week of January?'),
        Segment(835, 'Honestly no. The payment flow is not stable yet, we found two new problems on Friday.'),
        Segment(845, 'Then let’s move the beta to the twelfth and test it properly.'),
        Segment(854, 'Fine for us, as long as we get a short demo every Friday until then.'),
        Segment(862, 'In that case I will move the support training by one week as well.'),
        Segment(874, 'Amira, can you send the client the updated planning tomorrow?'),
      ],
    ),
    Meeting(
      id: 'design',
      title: 'Design review: onboarding',
      date: ago(4, 10, 0),
      durationSec: 1680,
      cassette: Cassette.petrol,
      summary:
          'The onboarding is cut from five screens to three. Account creation moves to the end, after people have seen the app work once.',
      decisions: const [
        Decision('Onboarding goes from five screens to three', start: 312),
        Decision('Account creation moves to the last step', start: 540),
      ],
      tasks: const [
        TaskItem(text: 'Review the onboarding copy', owner: 'Amira', due: '24 Dec', start: 312),
        TaskItem(text: 'Update the three onboarding screens', owner: 'Youssef', due: '28 Dec', start: 540),
      ],
      transcript: const [
        Segment(298, 'Five screens is too many, people leave on the third one.'),
        Segment(312, 'I would keep three: what it does, one example, then permissions.'),
        Segment(540, 'And the account comes last, once they have seen it work.'),
      ],
    ),
    Meeting(
      id: 'weekly',
      title: 'Weekly sync',
      date: ago(6, 9, 30),
      durationSec: 1140,
      cassette: Cassette.ochre,
      summary: 'A quiet week. The login timeout is the only open problem and Karim is looking into it.',
      decisions: const [
        Decision('The login timeout is fixed before any new feature', start: 205),
      ],
      tasks: const [
        TaskItem(text: 'Fix the login timeout', owner: 'Karim', due: '28 Dec', start: 221),
      ],
      transcript: const [
        Segment(190, 'The login still times out on slow connections.'),
        Segment(205, 'Let’s fix that before we start anything new.'),
        Segment(221, 'I’ll take it, it should be done by the 28th.'),
      ],
    ),
    Meeting(
      id: 'budget',
      title: 'Budget 2027',
      date: ago(8, 15, 0),
      durationSec: 4080,
      cassette: Cassette.teal,
      summary:
          'The team agreed on a first version of the 2027 budget. Hosting costs need a second quote before it is final.',
      decisions: const [
        Decision('First version of the 2027 budget approved', start: 1290),
      ],
      tasks: const [
        TaskItem(text: 'Ask for a second hosting quote', owner: 'Sonia', due: '4 Jan', start: 1290),
      ],
      transcript: const [
        Segment(1275, 'Hosting is the only number I am not sure about.'),
        Segment(1290, 'Then we approve this version and get a second quote.'),
      ],
    ),
  ];
}

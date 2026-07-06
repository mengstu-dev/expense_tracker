 Future<void> scheduleDailyReminder() async {
await _notificationsPlugin.zonedSchedule(
0,
'Time to log your expenses!',
'Keep your budget on track. Add your expenses for today.',
// 20 represents 8:00 PM (which is night 2:00 local Ethiopian time)
_nextInstanceOfTime(20, 0),
const NotificationDetails(
android: AndroidNotificationDetails(
'expense_reminder_channel',
'Expense Reminders',
channelDescription: 'Daily reminder to log your expenses',
importance: Importance.max,
priority: Priority.high,
sound: RawResourceAndroidNotificationSound('alarm_sound'), // Optional: custom sound
playSound: true,
),
),
androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
uiLocalNotificationDateInterpretation:
UILocalNotificationDateInterpretation.absoluteTime,
matchDateTimeComponents: MatchDateTimeComponents.time, // Repeats every single day
);
}
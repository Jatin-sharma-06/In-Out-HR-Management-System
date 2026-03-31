public class AttendanceReminderScheduler implements Schedulable {

    public void execute(SchedulableContext sc) {
        AttendanceReminderService.processDailyAttendanceReminders();
    }
}
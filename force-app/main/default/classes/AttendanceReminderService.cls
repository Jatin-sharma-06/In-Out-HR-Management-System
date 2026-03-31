public class AttendanceReminderService {
//Helper code
    public static void processDailyAttendanceReminders() {

        //SEnd today's attendance records
        List<Attendance__c> todayAttendanceList = [SELECT Id, Employee__c, Employee__r.Email__c, In_Time__c, Out_Time__c FROM Attendance__c WHERE CreatedDate = TODAY ];

        Set<Id> employeeWithAttendance = new Set<Id>();
        for (Attendance__c attendanceRecord : todayAttendanceList) {
            if (attendanceRecord.Employee__c != null) {
                employeeWithAttendance.add(attendanceRecord.Employee__c);
            }
        }

        // get the data of emplyees who do not mark there attendance yet
        List<Attendance__c> incompleteAttendanceList = new List<Attendance__c>();
        for (Attendance__c attendanceRecord : todayAttendanceList) {
            if (attendanceRecord.In_Time__c == null || attendanceRecord.Out_Time__c == null) {
                incompleteAttendanceList.add(attendanceRecord);
            }
        }

        List<Employee__c> employeesWithoutAttendance = [ SELECT Id, Email__c FROM Employee__c WHERE Id NOT IN :employeeWithAttendance ];

        
        AttendanceReminderNotificationService.sendReminderEmails(incompleteAttendanceList, employeesWithoutAttendance);
    }
}
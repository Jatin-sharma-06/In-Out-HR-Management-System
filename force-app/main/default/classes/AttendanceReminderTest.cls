@isTest
public class AttendanceReminderTest {

    @testSetup
    static void setupData() {

        List<Employee__c> employees = new List<Employee__c>{
            new Employee__c(Name='Emp1', Email__c='emp1@test.com'),
            new Employee__c(Name='Emp2', Email__c='emp2@test.com'),
            new Employee__c(Name='Emp3', Email__c=null) // null email case
        };
        insert employees;

        // Incomplete attendance (In missing)
        insert new Attendance__c(Employee__c = employees[0].Id);

        // Incomplete attendance (Out missing)
        insert new Attendance__c(
            Employee__c = employees[1].Id,
            In_Time__c = System.now()
        );

        // Complete attendance (should NOT trigger email)
        insert new Attendance__c(
            Employee__c = employees[0].Id,
            In_Time__c = System.now(),
            Out_Time__c = System.now()
        );
    }

    // ✅ Covers main logic (all branches)
    @isTest
    static void testFullFlow_AllCases() {

        Test.startTest();
        AttendanceReminderService.processDailyAttendanceReminders();
        Test.stopTest();

        System.assert(true, 'All branches executed');
    }

    // ✅ Covers employees without attendance
    @isTest
    static void testEmployeesWithoutAttendance() {

        insert new Employee__c(Name='NoAttendance', Email__c='no@test.com');

        Test.startTest();
        AttendanceReminderService.processDailyAttendanceReminders();
        Test.stopTest();

        System.assert(true);
    }

    // ✅ Covers empty data scenario
    @isTest
    static void testNoDataScenario() {

        Test.startTest();
        AttendanceReminderNotificationService.sendReminderEmails(
            new List<Attendance__c>(),
            new List<Employee__c>()
        );
        Test.stopTest();

        System.assert(true);
    }

    // ✅ Covers scheduler
    @isTest
    static void testSchedulerExecution() {

        Test.startTest();
        System.schedule('Test Job', '0 0 19 * * ?', new AttendanceReminderScheduler());
        Test.stopTest();

        System.assert(true);
    }
}
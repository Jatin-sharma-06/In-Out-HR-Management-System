@isTest
public class LeaveRequestTest {
    
    @isTest
    static void testLeaveInsertAndDeduction(){

        // Create Employee
        Employee__c emp = new Employee__c(
            Name = 'Test Employee',
            Available_PL__c = 10,
            Available_CL__c = 5,
            Email__c = 'TestEmployee@gmail.com'
        );
        insert emp;

        // Create Leave Request (3 days PL)
        Leave_Request__c leaveRec = new Leave_Request__c(
            Employee__c = emp.Id,
            Leave_Type__c = 'PL',
            Status__c = 'Approved',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(2)
        );

        insert leaveRec;

        // Verify deduction
        Employee__c updatedEmp = [
            SELECT Available_PL__c
            FROM Employee__c
            WHERE Id = :emp.Id
        ];

        System.assertEquals(7, updatedEmp.Available_PL__c);
    }


    @isTest
    static void testInsufficientLeave(){

        Employee__c emp = new Employee__c(
            Name = 'Test Employee 2',
            Available_PL__c = 2,
            Available_CL__c = 2,
            Email__c = 'TestEmployee@gmail.com'
        );
        insert emp;

        Leave_Request__c leaveRec = new Leave_Request__c(
            Employee__c = emp.Id,
            Leave_Type__c = 'PL',
            Status__c = 'Approved',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(5) // 6 days > 2 available
        );

        Test.startTest();
        try{
            insert leaveRec;
            System.assert(false); // should not reach here
        }
        catch(Exception e){
            System.assert(e.getMessage().contains('Insufficient'));
        }
        Test.stopTest();
    }


    @isTest
    static void testLeaveUpdate(){

        Employee__c emp = new Employee__c(
            Name = 'Test Employee 3',
            Available_PL__c = 10,
            Available_CL__c = 5,
            Email__c = 'TestEmployee3@gmail.com'
        );
        insert emp;

        Leave_Request__c leaveRec = new Leave_Request__c(
            Employee__c = emp.Id,
            Leave_Type__c = 'PL',
            Status__c = 'Approved',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(1) // 2 days
        );

        insert leaveRec;

        // Update leave → increase days
        leaveRec.End_Date__c = Date.today().addDays(3); // 4 days total
        update leaveRec;

        Employee__c updatedEmp = [
            SELECT Available_PL__c
            FROM Employee__c
            WHERE Id = :emp.Id
        ];

        System.assertEquals(6, updatedEmp.Available_PL__c);
    }


    @isTest
    static void testLeaveDelete(){

        Employee__c emp = new Employee__c(
            Name = 'Test Employee 4',
            Available_PL__c = 10,
            Available_CL__c = 5,
            Email__c = 'TestEmployee@gmail.com'
        );
        insert emp;

        Leave_Request__c leaveRec = new Leave_Request__c(
            Employee__c = emp.Id,
            Leave_Type__c = 'PL',
            Status__c = 'Approved',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(2) // 3 days
        );

        insert leaveRec;

        delete leaveRec;

        Employee__c updatedEmp = [
            SELECT Available_PL__c
            FROM Employee__c
            WHERE Id = :emp.Id
        ];

        // Balance restored
        System.assertEquals(10, updatedEmp.Available_PL__c);
    }

}
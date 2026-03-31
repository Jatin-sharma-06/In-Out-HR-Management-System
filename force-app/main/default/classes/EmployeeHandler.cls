public class EmployeeHandler {
    
    public static void afterInsert(List<Employee__c> newList) {
        EmployeeHelper.handleSharing(newList, null);
    }
    
    public static void afterUpdate(List<Employee__c> newList, Map<Id, Employee__c> oldMap) {
        EmployeeHelper.handleSharing(newList, oldMap);
    }
}
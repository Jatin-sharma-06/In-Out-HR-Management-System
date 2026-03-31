public class LeaveRequestTriggerHandler {

    // BEFORE
    public static void beforeInsertHandler(List<Leave_Request__c> leaveRequestList){
        LeaveRequestHelper.validateLeaveBalance(leaveRequestList, null);
    }

    public static void beforeUpdateHandler(List<Leave_Request__c> leaveRequestList, Map<Id, Leave_Request__c> oldMap){
        LeaveRequestHelper.validateLeaveBalance(leaveRequestList, oldMap);
    }

    // AFTER
    public static void afterInsertHandler(List<Leave_Request__c> leaveRequestList){
        LeaveRequestHelper.handleInsert(leaveRequestList);
    }

    public static void afterUpdateHandler(List<Leave_Request__c> leaveRequestList, Map<Id, Leave_Request__c> oldMap){
        LeaveRequestHelper.handleUpdate(leaveRequestList, oldMap);
    }

    public static void afterDeleteHandler(List<Leave_Request__c> leaveRequestList){
        LeaveRequestHelper.handleDelete(leaveRequestList);
    }
}
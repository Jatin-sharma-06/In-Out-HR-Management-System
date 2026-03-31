trigger EmployeeTrigger on Employee__c (after insert, after update) {
    
    if(Trigger.isAfter) {
        if(Trigger.isInsert) {
            EmployeeHandler.afterInsert(Trigger.new);
        }
        if(Trigger.isUpdate) {
            EmployeeHandler.afterUpdate(Trigger.new, Trigger.oldMap);
        }
    }
}
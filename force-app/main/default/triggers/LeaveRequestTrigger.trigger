trigger LeaveRequestTrigger on Leave_Request__c (before insert, before update, after insert, after update, after delete) {

    if(Trigger.isBefore){
        if(Trigger.isInsert){
            LeaveRequestTriggerHandler.beforeInsertHandler(Trigger.new);
        }
        if(Trigger.isUpdate){
            LeaveRequestTriggerHandler.beforeUpdateHandler(Trigger.new, Trigger.oldMap);
        }
    }

    if(Trigger.isAfter){
        if(Trigger.isInsert){
            LeaveRequestTriggerHandler.afterInsertHandler(Trigger.new);
        }
        if(Trigger.isUpdate){
            LeaveRequestTriggerHandler.afterUpdateHandler(Trigger.new, Trigger.oldMap);
        }
        if(Trigger.isDelete){
            LeaveRequestTriggerHandler.afterDeleteHandler(Trigger.old);
        }
    }
}
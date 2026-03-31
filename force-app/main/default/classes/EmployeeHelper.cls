public class EmployeeHelper {
    
    public static void handleSharing(List<Employee__c> newList, Map<Id, Employee__c> oldMap) {
        
        List<Employee__Share> shareList = new List<Employee__Share>();
        
        for(Employee__c emp : newList) {
            
            // process if User__c is present
            if(emp.User__c != null) {
                
                // update only if lookup changed
                if(oldMap != null) {
                    Employee__c oldRec = oldMap.get(emp.Id);
                    
                    if(oldRec.User__c == emp.User__c) {
                        continue;
                    }
                }
                
                Employee__Share share = new Employee__Share();
                share.ParentId = emp.Id;
                share.UserOrGroupId = emp.User__c;
                share.AccessLevel = 'Edit';
                share.RowCause = Schema.Employee__Share.RowCause.Manual;
                
                shareList.add(share);
            }
        }
        
        if(!shareList.isEmpty()) {
            try {
                insert shareList;
            } catch(Exception e) {
                System.debug('Error while sharing Employee records: ' + e.getMessage());
            }
        }
    }
}
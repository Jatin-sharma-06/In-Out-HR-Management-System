public class LeaveRequestHelper {

    public static Decimal calculateDays(Date startDate, Date endDate){
        if(startDate == null || endDate == null){
            return 0;
        }
        if(endDate < startDate){
            return 0;
        }
        return startDate.daysBetween(endDate) + 1;
    }

    public static void validateLeaveBalance(List<Leave_Request__c> leaveRequestList, Map<Id, Leave_Request__c> oldMap){
        Set<Id> employeeIdSet = new Set<Id>();

        for(Leave_Request__c leaveRecord : leaveRequestList){
            if(leaveRecord.Employee__c != null){
                employeeIdSet.add(leaveRecord.Employee__c);
            }
        }

        if(employeeIdSet.isEmpty()){
            return;
        }

        Map<Id, Employee__c> employeeMap = new Map<Id, Employee__c>([SELECT Id, Available_PL__c, Available_CL__c FROM Employee__c WHERE Id IN :employeeIdSet]);

        for(Leave_Request__c leaveRecord : leaveRequestList){
            if(leaveRecord.Employee__c == null){
                continue;
            }

            Employee__c employeeRecord = employeeMap.get(leaveRecord.Employee__c);

            Decimal newDays = calculateDays(leaveRecord.Start_Date__c, leaveRecord.End_Date__c);

            Decimal oldDays = 0;

            if(oldMap != null && oldMap.containsKey(leaveRecord.Id)){

                Leave_Request__c oldRecord = oldMap.get(leaveRecord.Id);

                oldDays = calculateDays(oldRecord.Start_Date__c, oldRecord.End_Date__c);
            }

            Decimal requiredDays = newDays;

            if(oldMap != null){
                requiredDays = newDays - oldDays;
            }

            if(leaveRecord.Status__c == 'Approved'){
                if(leaveRecord.Leave_Type__c == 'PL'){
                    Decimal availablePL = employeeRecord.Available_PL__c == null ? 0 : employeeRecord.Available_PL__c;
                    if(requiredDays > availablePL){
                        leaveRecord.addError('Insufficient PL balance. Available: ' + availablePL);
                    }
                }

                else if(leaveRecord.Leave_Type__c == 'CL'){
                    Decimal availableCL = employeeRecord.Available_CL__c == null ? 0 : employeeRecord.Available_CL__c;

                    if(requiredDays > availableCL){
                        leaveRecord.addError('Insufficient CL balance. Available: ' + availableCL);
                    }
                }
            }
        }
    }

    public static void handleInsert(List<Leave_Request__c> leaveRequestList){
        Map<Id, Decimal> plMap = new Map<Id, Decimal>();
        Map<Id, Decimal> clMap = new Map<Id, Decimal>();

        for(Leave_Request__c leaveRecord : leaveRequestList){
            if(leaveRecord.Status__c == 'Approved' && leaveRecord.Employee__c != null){
                Decimal days = calculateDays(leaveRecord.Start_Date__c, leaveRecord.End_Date__c);

                if(leaveRecord.Leave_Type__c == 'PL'){
                    plMap.put(leaveRecord.Employee__c, plMap.containsKey(leaveRecord.Employee__c) ? plMap.get(leaveRecord.Employee__c) + days : days);
                }

                else if(leaveRecord.Leave_Type__c == 'CL'){
                    clMap.put(leaveRecord.Employee__c, clMap.containsKey(leaveRecord.Employee__c) ? clMap.get(leaveRecord.Employee__c) + days : days);
                }
            }
        }
        updateEmployeeLeaves(plMap, clMap);
    }

    public static void handleUpdate(List<Leave_Request__c> newList, Map<Id, Leave_Request__c> oldMap){
        Map<Id, Decimal> plMap = new Map<Id, Decimal>();
        Map<Id, Decimal> clMap = new Map<Id, Decimal>();

        for(Leave_Request__c newRecord : newList){
            Leave_Request__c oldRecord = oldMap.get(newRecord.Id);

            if(newRecord.Employee__c == null){
                continue;
            }

            Decimal oldDays = calculateDays(oldRecord.Start_Date__c, oldRecord.End_Date__c);
            Decimal newDays = calculateDays(newRecord.Start_Date__c, newRecord.End_Date__c);

            if(oldRecord.Status__c == 'Approved' && newRecord.Status__c != 'Approved'){
                newDays = -oldDays;
            }
            else if(oldRecord.Status__c != 'Approved' && newRecord.Status__c == 'Approved'){
                // newDays already correct
            }
            else if(oldRecord.Status__c == 'Approved' && newRecord.Status__c == 'Approved'){
                newDays = newDays - oldDays;
            }
            else{
                newDays = 0;
            }

            if(newRecord.Leave_Type__c == 'PL'){
                plMap.put(newRecord.Employee__c, plMap.containsKey(newRecord.Employee__c) ? plMap.get(newRecord.Employee__c) + newDays : newDays);
            }
            else if(newRecord.Leave_Type__c == 'CL'){
                clMap.put(newRecord.Employee__c, clMap.containsKey(newRecord.Employee__c) ? clMap.get(newRecord.Employee__c) + newDays : newDays);
            }
        }

        updateEmployeeLeaves(plMap, clMap);
    }

    public static void handleDelete(List<Leave_Request__c> leaveRequestList){
        Map<Id, Decimal> plMap = new Map<Id, Decimal>();
        Map<Id, Decimal> clMap = new Map<Id, Decimal>();

        for(Leave_Request__c leaveRecord : leaveRequestList){
            if(leaveRecord.Status__c == 'Approved' && leaveRecord.Employee__c != null){

                Decimal days = calculateDays(leaveRecord.Start_Date__c, leaveRecord.End_Date__c);

                if(leaveRecord.Leave_Type__c == 'PL'){
                    plMap.put(leaveRecord.Employee__c, plMap.containsKey(leaveRecord.Employee__c) ? plMap.get(leaveRecord.Employee__c) - days : -days);
                }

                else if(leaveRecord.Leave_Type__c == 'CL'){
                    clMap.put(leaveRecord.Employee__c, clMap.containsKey(leaveRecord.Employee__c) ? clMap.get(leaveRecord.Employee__c) - days : -days);
                }
            }
        }

        updateEmployeeLeaves(plMap, clMap);
    }

    // ===================== FINAL UPDATE =====================

    public static void updateEmployeeLeaves(Map<Id, Decimal> plMap, Map<Id, Decimal> clMap){
        Set<Id> employeeIdSet = new Set<Id>();
        employeeIdSet.addAll(plMap.keySet());
        employeeIdSet.addAll(clMap.keySet());

        if(employeeIdSet.isEmpty()){
            return;
        }

        List<Employee__c> employeeList = [ SELECT Id, Available_PL__c, Available_CL__c FROM Employee__c WHERE Id IN :employeeIdSet ];

        for(Employee__c employeeRecord : employeeList){

            if(plMap.containsKey(employeeRecord.Id)){
                employeeRecord.Available_PL__c =
                    (employeeRecord.Available_PL__c == null ? 0 : employeeRecord.Available_PL__c)
                    - plMap.get(employeeRecord.Id);
            }

            if(clMap.containsKey(employeeRecord.Id)){
                employeeRecord.Available_CL__c = (employeeRecord.Available_CL__c == null ? 0 : employeeRecord.Available_CL__c) - clMap.get(employeeRecord.Id);
            }
        }

        update employeeList;
    }
}
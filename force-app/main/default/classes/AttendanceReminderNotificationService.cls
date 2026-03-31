public class AttendanceReminderNotificationService {
	//Handler code
    // Safe template fetch with try-catch
    private static Id getTemplateIdSafe() {
        try {
            return [
                SELECT Id
                FROM EmailTemplate
                WHERE DeveloperName = 'Attendance_Reminder_Template'
                LIMIT 1
            ].Id;
        } catch (Exception e) {
            return null; // if template not found
        }
    }

    public static void sendReminderEmails(
        List<Attendance__c> incompleteAttendanceList,
        List<Employee__c> employeesWithoutAttendance
    ) {

        Id templateId = getTemplateIdSafe();
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

        // Incomplete Attendance
        for (Attendance__c att : incompleteAttendanceList) {

            if (att.Employee__r.Email__c != null) {

                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();

                // Always safe approach → use ToAddresses
                mail.setToAddresses(new List<String>{att.Employee__r.Email__c});

                if (templateId != null) {
                    // Template available → use it (limited merge support)
                    mail.setTemplateId(templateId);
                    mail.setWhatId(att.Id);
                } else {
                    // Fallback
                    mail.setSubject('Attendance Reminder');
                    mail.setPlainTextBody('Your attendance is incomplete. Please update Punch In/Out.');
                }

                mail.setSaveAsActivity(false);
                emails.add(mail);
            }
        }

        //  No Attendance Record
        for (Employee__c emp : employeesWithoutAttendance) {

            if (emp.Email__c != null) {

                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setToAddresses(new List<String>{emp.Email__c});
                mail.setSubject('Attendance Reminder');
                mail.setPlainTextBody('You have not marked attendance today.');

                emails.add(mail);
            }
        }

        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
        }
    }
}
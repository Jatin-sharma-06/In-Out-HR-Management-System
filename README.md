## 📌 Overview :
The **In & Out HRM System** is a Salesforce-based application designed to manage employee attendance, timesheets, and leave approvals with automation, validation, and role-based security.

This project simulates a real-world organizational workflow where employees log daily work hours, managers approve leaves, and the system ensures data consistency through automation.


## 🏗️ Project Architecture

This project is built using the **Salesforce DX (SFDX) structure**, enabling scalable and modular development.

### 📁 Project Structure
<p>

IN-OUT-HR-MANAGEMENT-SYSTEM/ 
│
├── force-app/
│ └── main/
│ └── default/
│ ├── classes/ # Apex Classes
│ ├── triggers/ # Apex Triggers
│ ├── objects/ # Custom Objects
│ ├── flows/ # Screen Flows
│ ├── layouts/
│ └── permissionsets/
│
├── scripts/
├── config/
├── package.json
├── sfdx-project.json
└── README.md

</p>
## 🧩 Features Implemented

### 🔹 1. Custom Objects (Schema Design)
- Employee__c  
- Project__c  
- Timesheet__c  
- Attendance__c  
- Leave_Request__c  

Includes relationships, lookup fields, and HR-specific attributes.


### 🔹 2. Screen Flow (Automation)
- Punch In / Punch Out system  
- Dynamic timesheet entry  
- Validation for daily working hours  
- Reason capture for short/extra hours  


### 🔹 3. Validation Rules
- Enforced **exact 8-hour work logging**
- Mandatory reason for:
  - Less than 8 hours  
  - More than 8 hours  
- Minimum character validation  


### 🔹 4. Approval Process
- Two-level approval:
  - Tech Lead → Manager  
- Automatic status updates:
  - Approved / Rejected  


### 🔹 5. Apex Trigger
- Auto-create Timesheet records when leave is approved  
- Sets:
  - Project = "Leave"  
  - Hours = 0  
  - Reason = "On Approved Leave"
 
    
### 🔹 6. Async Apex (Scheduler)
- Runs daily at 7 PM  
- Identifies employees with missing timesheets  
- Sends reminder notifications  


### 🔹 7. Reports & Analytics
- Weekly and Monthly reports  
- Employee productivity tracking  
- Project-wise hour distribution  


### 🔐 8. Data Security
- Role-based access control  
- Profile & Permission Set configuration  
- Restricted access to setup (gear icon hidden)  
- Object-level & field-level security enforced  


## 🛠️ Tech Stack

- Salesforce Platform  
- Apex (Classes, Triggers)  
- SOQL  
- Flows (Screen Flow)  
- Validation Rules  
- Approval Processes  
- Async Apex (Scheduler)
  

## ⚙️ Setup Instructions

### 1. Clone the Repository
  git clone https://github.com/your-username/In-Out-HRM-System-Salesforce.git
  cd In-Out-HRM-System-Salesforce

2. Authorize Salesforce Org**
  sfdx auth:web:login
3. Deploy Source
sfdx force:source:deploy -p force-app
🧪 Testing Strategy
      Created multiple users:
        Employee
        Tech Lead
        Manager
        Tested:
        Punch In/Out flow
        Timesheet validation
        Leave approval process
        Trigger automation
        Scheduler execution
🧠 Key Learnings
Real-world Salesforce system design
    Asynchronous processing using Apex
    Approval Process automation
    Data security implementation
    Flow + Apex integration
🚀 Future Enhancements
    Mobile UI optimization
    Email templates for notifications
    Dashboard improvements
    Integration with external HR systems


👨‍💻 Author
   Jatin Sharma (Salesforce Developer | Java & SDE Aspirant)

📎 GitHub Repository

👉 https://github.com/Jatin-sharma-06/In-Out-HR-Management-System


⭐ Contribution
Feel free to fork this repository and enhance the system with additional features.
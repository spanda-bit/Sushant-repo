public class DisableUsersJob implements Schedulable{
    public static Auto_Disable_Users_Settings__c  settings = Auto_Disable_Users_Settings__c.getOrgDefaults();
    public static list<string> skipUsers = new list<string>();
    
    public Void execute(SchedulableContext context){
        disableUsers();
    }
    
    public static void disableUsers(){
        list<groupMember> groupMembers =[select userOrGroupId from groupMember where group.DeveloperName=:settings.users_to_skip_group__c];
        list<groupMember> notifyMembers =[select userOrGroupId from groupMember where group.DeveloperName=:settings.users_to_notify_Group__c];
        list<string> userIds = new list<string>();
        list<string> emails = new list<string>();
        
        for(groupMember gp:notifyMembers){
            userIds.add(gp.userOrGroupId);   
        }
        
        list<user> userEmailNotification = [select id, email from user where id in:userIds];
        for(user u:userEmailNotification){
            emails.add(u.email);
        }
        
        for(groupMember gm:groupMembers){
            skipUsers.add(gm.userOrGroupId);
        }        
        
        list<string> userNamesDeactivation = new list<string>();
        list<string> userNamesNotification = new list<string>();
        
        datetime notify = datetime.now()- settings.notification_days__c;
        datetime deactivate = datetime.now()- settings.deactivation_days__c;
        
        list<user> usersToDeactivate = [Select username From user where (lastLoginDate<=:deactivate or (lastLoginDate=null and createdDate <=:deactivate)) and  id not in:skipUsers and isActive=true];
        list<user> userstoNotify =[Select id, email,userName,IsActive from user where (lastLoginDate<=:notify or (lastLoginDate=null and createdDate<=:notify))and (lastLoginDate>=:deactivate or (lastLoginDate=null and createdDate>=:deactivate)) and id not in:skipUsers and isActive=true];      
        
        for(user u:usersToDeactivate){
            userNamesDeactivation.add(u.username);
        }
        
        list<messaging.singleEmailMessage> emailList = new list<messaging.singleEmailMessage>();
        EmailTemplate disableEmailTemplate = [select Id,name, Subject, HtmlValue, Body 
                                              from EmailTemplate 
                                              where name='Automatic User Disablement Notification'];
        
        for(user u:userstoNotify){
            userNamesNotification.add(u.username);
            messaging.singleEmailMessage message = new messaging.singleEmailMessage();
            message.setTargetObjectId(u.id);
            message.setTemplateId(disableEmailTemplate.id);
            message.setSaveAsActivity(false);
            emailList.add(message);
        }
        
        EmailTemplate notificationEmailTemplate = [select Id,Name, Subject, HtmlValue, Body 
                                                   from EmailTemplate 
                                                   where name='Automatic User Deactivate and Notified Email'];
        
        Messaging.singleEmailMessage message = new messaging.singleEmailMessage();
        
        string subject = notificationEmailTemplate.Subject;
        string htmlBody = notificationEmailTemplate.HtmlValue;
        string htmlBody1 = htmlBody.replace('{!User.NotifiedUsers}', json.serializePretty(userNamesNotification));
        string htmlBody2 = htmlBody1.replace('{!User.DeactivatedUsers}', json.serializePretty(userNamesDeactivation));
        
        message.setSubject(subject);
        message.sethtmlBody(htmlBody2);
        message.setToAddresses(emails);
        emailList.add(message);
        messaging.sendEmail(emailList);
        
        // Call Future Method
        usersForDeactivate(deactivate);
    }
    
    @future
    static void usersForDeactivate(DateTime deactivate){
        list<groupMember> groupMembers =[select userOrGroupId from groupMember where group.DeveloperName=:settings.users_to_skip_group__c];
        for(groupMember gm:groupMembers){
            skipUsers.add(gm.userOrGroupId);
        }
        list<user> usersToDeactivate = [Select id, username,IsActive From user where (lastLoginDate<=:deactivate or (lastLoginDate=null and createdDate <=:deactivate)) and  id not in:skipUsers and isActive=true];
        for(user u:usersToDeactivate){
            u.isActive=false;
        }
        List<Database.SaveResult> updateResults = Database.update(usersToDeactivate, false);
		GpCrmI_Logger.saveLogs(updateResults, 'User', 'DisableUsersJob');
    }
}
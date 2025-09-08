@isTest(IsParallel=true)
private class TaskTriggerTest {
    @isTest static void testTaskTriggerDescription() {
        // Create a new Task with Primary_Reason__c set to 'Professional Unhappy with G-P' and mandatory Subject
        Task task1 = new Task(Subject = 'Task 1', Primary_Reason__c = 'Professional Unhappy with G-P', Secondary_Reason__c ='G-P Benefits');
        
        // Create a new Task with Primary_Reason__c set to 'Professional Situation' and mandatory Subject
        Task task2 = new Task(Subject = 'Task 2', Primary_Reason__c = 'Professional Situation',Secondary_Reason__c ='Accepted Offer Elsewhere');
        
        // Create a new Task with Primary_Reason__c set to a different value and mandatory Subject
        Task task3 = new Task(Subject = 'Task 3', Primary_Reason__c = 'G-P Reasons', Secondary_Reason__c ='Not able to sponsor Visa');
        
        // Insert the tasks to trigger the TaskTrigger
        Test.startTest();
        insert new List<Task>{task1, task2, task3};
        Test.stopTest();
        
        // Query the tasks after the trigger execution
        List<Task> tasks = [SELECT Description FROM Task WHERE Id IN :new List<Id>{task1.Id, task2.Id, task3.Id}];
        
        // Assert that the Description is set correctly for the first two tasks
        System.assertEquals('Ask the customer the reason and if there is a Backfill/GP Recruit opportunity', tasks[0].Description);
        System.assertEquals('Ask the customer the reason and if there is a Backfill/GP Recruit opportunity', tasks[1].Description);
        
        // Assert that the Description is null for the third task
        System.assertEquals(null, tasks[2].Description);
    }
}
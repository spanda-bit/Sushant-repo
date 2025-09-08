/*******************************************************************************************
* @Name         ScheduleZendeskCallOut 
* @Author       Yuvraj 
* @Date         05/11/2023
* @Description  This class call BatchZendeskCallOut class in the evenry night.
*********************************************************************************************/
global class ScheduleZendeskCallOut implements Schedulable {
    global void execute(SchedulableContext SC) {
        BatchZendeskCallOut batchObj = new BatchZendeskCallOut(); 
        Database.executeBatch(batchObj);
    }
}
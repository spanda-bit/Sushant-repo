/**************************************************************************
* @Name         ScheduleZendeskCallOutTest 
* @Author       Yuvraj 
* @Date         05/23/2023
* @Description  This class code coverage ScheduleZendeskCallOut apex class
**************************************************************************/
@isTest
public class ScheduleZendeskCallOutTest {
    
     @isTest
    static void excuteScheduleTest(){ 
        Test.startTest();
        SchedulableContext sc = null;
        ScheduleZendeskCallOut tsc = new ScheduleZendeskCallOut();
        tsc.execute(sc);
        Test.stopTest();     
    }
}
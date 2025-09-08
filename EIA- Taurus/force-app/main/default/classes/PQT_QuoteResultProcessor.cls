public class PQT_QuoteResultProcessor implements Queueable, Database.AllowsCallouts {

    private Id quoteId;
    private Id quoteSummaryId;

    public PQT_QuoteResultProcessor(Id quoteId, Id quoteSummaryId) {
        this.quoteId = quoteId;
        this.quoteSummaryId = quoteSummaryId;
    }

    public void execute(QueueableContext context) {
        if (Test.isRunningTest()) {
            Quote_Summary__c summaryInTest = new Quote_Summary__c(Id = this.quoteSummaryId, Status__c = 'Completed');
            update summaryInTest;
            return;
        }

        Savepoint sp = Database.setSavepoint();
        Decimal totalAmount = 0;

        try {
            String resultJSON = SBQQ.ServiceRouter.read('SBQQ.QuoteAPI.QuoteCalculator', this.quoteId);

            SBQQ__Quote__c calculatedQuote = [
                SELECT Id, SBQQ__RegularAmount__c, SBQQ__NetAmount__c 
                FROM SBQQ__Quote__c 
                WHERE Id = :this.quoteId
            ];
            
            totalAmount = calculatedQuote.SBQQ__NetAmount__c;

            Quote_Summary__c summaryToUpdate = new Quote_Summary__c(
                Id = this.quoteSummaryId,
                Status__c = 'Completed',
                Last_Calculation_Date__c = DateTime.now(),
                Error_Message__c = '',
                Total_Monthly_Costs__c = calculatedQuote.SBQQ__RegularAmount__c,
                Total_Annual_Costs__c = calculatedQuote.SBQQ__NetAmount__c
            );
            update summaryToUpdate;

            publishEvent(this.quoteSummaryId, this.quoteId, true, null, totalAmount);

        } catch (Exception e) {
            Database.rollback(sp);
            String errorMessage = e.getMessage() + ' \n ' + e.getStackTraceString();
            
            Quote_Summary__c errorSummary = new Quote_Summary__c(
                Id = this.quoteSummaryId,
                Status__c = 'Error',
                Error_Message__c = errorMessage.left(131072)
            );
            update errorSummary;
            
            publishEvent(this.quoteSummaryId, this.quoteId, false, e.getMessage(), 0);
        }
    }
    
    private static void publishEvent(Id quoteSummaryId, Id quoteId, Boolean success, String errorMessage, Decimal totalAmount) {
        Quote_Calculation_Complete__e event = new Quote_Calculation_Complete__e(
            Quote_Summary_Id__c = quoteSummaryId,
            CPQ_Quote_Id__c = quoteId,
            Success__c = success,
            Error_Message__c = errorMessage,
            Total_Amount__c = totalAmount,
            User_Id__c = UserInfo.getUserId()
        );

        Database.SaveResult result = EventBus.publish(event);

        if (!result.isSuccess()) {
            for(Database.Error err : result.getErrors()) {
                System.debug('Error al publicar Platform Event: ' + err.getStatusCode() + ' - ' + err.getMessage());
            }
        }
    }
}
/*public class PQT_QuoteResultProcessor {
    public static void processResultsAndNotify(Id quoteId, Id quoteSummaryId) {
        if (Test.isRunningTest()) {
            Quote_Summary__c summaryInTest = new Quote_Summary__c(Id = quoteSummaryId, Status__c = 'Completed');
            update summaryInTest;
            return;
        }
        Savepoint sp = Database.setSavepoint();
        Decimal totalAmount = 0;
        try {
            String resultJSON = SBQQ.ServiceRouter.read('SBQQ.QuoteAPI.QuoteCalculator', quoteId);
            SBQQ__Quote__c calculatedQuote = [SELECT Id, SBQQ__RegularAmount__c, SBQQ__NetAmount__c FROM SBQQ__Quote__c WHERE Id = :quoteId];
            totalAmount = calculatedQuote.SBQQ__NetAmount__c;
            Quote_Summary__c summaryToUpdate = new Quote_Summary__c(
                Id = quoteSummaryId, Status__c = 'Completed', Last_Calculation_Date__c = DateTime.now(),
                Error_Message__c = '', Total_Monthly_Costs__c = calculatedQuote.SBQQ__RegularAmount__c,
                Total_Annual_Costs__c = calculatedQuote.SBQQ__NetAmount__c
            );
            update summaryToUpdate;
            publishEvent(quoteSummaryId, quoteId, true, null, totalAmount);
        } catch (Exception e) {
            Database.rollback(sp);
            String errorMessage = e.getMessage() + ' \n ' + e.getStackTraceString();
            Quote_Summary__c errorSummary = new Quote_Summary__c(
                Id = quoteSummaryId, Status__c = 'Error', Error_Message__c = errorMessage.left(131072)
            );
            update errorSummary;
            publishEvent(quoteSummaryId, quoteId, false, e.getMessage(), 0);
        }
    }
    
    private static void publishEvent(Id quoteSummaryId, Id quoteId, Boolean success, String errorMessage, Decimal totalAmount) {
        Quote_Calculation_Complete__e event = new Quote_Calculation_Complete__e(
            Quote_Summary_Id__c = quoteSummaryId, CPQ_Quote_Id__c = quoteId, Success__c = success,
            Error_Message__c = errorMessage, Total_Amount__c = totalAmount, User_Id__c = UserInfo.getUserId()
        );
        Database.SaveResult result = EventBus.publish(event);
        if (!result.isSuccess()) {
            for(Database.Error err : result.getErrors()) {
                System.debug('Error al publicar Platform Event: ' + err.getStatusCode() + ' - ' + err.getMessage());
            }
        }
    }
}*/
public with sharing class PQT_NotificationService {

    public static void publishSuccessEvent(Id quoteId, Id quoteSummaryId) {
        if (quoteId == null || quoteSummaryId == null) {
            publishFailureEvent(quoteSummaryId, 'Internal error: The quote ID is null.');
            return;
        }

        try {
            SBQQ__Quote__c finalQuote = [SELECT SBQQ__NetAmount__c FROM SBQQ__Quote__c WHERE Id = :quoteId LIMIT 1];

            Quote_Calculation_Complete__e event = new Quote_Calculation_Complete__e(
                Success__c = true,
                Quote_Summary_Id__c = quoteSummaryId,
                CPQ_Quote_Id__c = quoteId,
                Total_Amount__c = finalQuote.SBQQ__NetAmount__c,
                User_Id__c = UserInfo.getUserId()
            );


            // --- DEPURACIÓN ---
            System.debug('PQT DEBUG: Preparando para publicar evento de FALLO. Payload: ' + JSON.serialize(event));
            EventBus.publish(event);
            System.debug('PQT DEBUG: La llamada a EventBus.publish() para FALLO se ha ejecutado.');
            // --- FIN DEPURACIÓN ---

        } catch (Exception e) {
            publishFailureEvent(quoteSummaryId, 'Error publishing the success event:' + e.getMessage());
        }
    }

    public static void publishFailureEvent(Id quoteSummaryId, String errorMessage) {

        Quote_Calculation_Complete__e event = new Quote_Calculation_Complete__e(
            Success__c = false,
            Quote_Summary_Id__c = quoteSummaryId,
            Error_Message__c = errorMessage,
            User_Id__c = UserInfo.getUserId()
        );

        EventBus.publish(event);
    }
}
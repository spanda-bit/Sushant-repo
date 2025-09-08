// File: TurtlSendIntegrationAction.cls
public class TurtlSendIntegrationAction {
    @InvocableMethod(
        label='Send Turtl To External Service' 
        description='Sends the Turtl record to an external service'
    )
    public static List<String> sendTurtlToExternalService(List<Id> recordIds) {
        List<String> results = new List<String>();
        TurtlIntegration integrationInstance = new TurtlIntegration();
        for (Id recordId : recordIds) {
            results.add(integrationInstance.sendOrUpdateTurtlToExternalService(recordId, 'Send'));
        }
        return results;
    }
}
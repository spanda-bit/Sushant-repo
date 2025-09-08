// File: TurtUpdatelIntegrationAction.cls
public class TurtUpdatelIntegrationAction {
    @InvocableMethod(
        label='Update Turtl In External Service' 
        description='Updates the Turtl record in an external service'
    )
    public static List<String> updateTurtlInExternalService(List<Id> recordIds) {
        List<String> results = new List<String>();
        TurtlIntegration integrationInstance = new TurtlIntegration();
        for (Id recordId : recordIds) {
            results.add(integrationInstance.sendOrUpdateTurtlToExternalService(recordId, 'Update'));
        }
        return results;
    }
}
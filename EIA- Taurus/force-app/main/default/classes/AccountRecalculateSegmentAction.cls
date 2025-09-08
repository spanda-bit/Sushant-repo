/**
 * @description       : Covers corner cases when Account Segment has to be recalculated, used by Recalculate Segment screen flow
 * @author            : Maciej Konczal
 * @group             :
 * @last modified on  : 01-05-2024
 * @last modified by  : Maciej Konczal
 **/
public without sharing class AccountRecalculateSegmentAction {
    @InvocableMethod(
        label='Recalculate Segment'
        description='Recalculate Account Segment based on Account Id and Current Opp Id'
    )
    public static List<RecalculateSegmentResponse> recalculateSegment(List<RecalculateSegmentRequest> requests) {
        RecalculateSegmentResponse result = new RecalculateSegmentResponse();
        try {
            Id accountId = requests.get(0).accountId;
            Id currentOppId = requests.get(0).currentOppId;

            OpportunityTriggerService.calculateAccountSegmentation(new Map<Id, Id>{ accountId => currentOppId }, true);
            result.status = RecalculateSegmentResult.SUCCESS;
            result.resultMessage = System.Label.Recalculate_Segment_Success;
        } catch (Exception e) {
            result.status = RecalculateSegmentResult.FAIL;
            result.resultMessage = System.Label.Recalculate_Segment_Unexpected_Fail;
        }

        List<RecalculateSegmentResponse> resultList = new List<RecalculateSegmentResponse>();
        resultList.add(result);
        return resultList;
    }

    public class RecalculateSegmentRequest {
        @InvocableVariable
        public Id accountId;
        @InvocableVariable
        public Id currentOppId;
    }

    public class RecalculateSegmentResponse {
        @InvocableVariable
        public RecalculateSegmentResult status;
        @InvocableVariable
        public String resultMessage;
    }

    public enum RecalculateSegmentResult {
        SUCCESS,
        FAIL
    }
}
/**
 * @description       : Stores Opportunity constants, lazy loading approach
 * @author            : Maciej Konczal
 * @group             :
 * @last modified on  : 12-19-2023
 * @last modified by  : Maciej Konczal
 **/
public class OpportunityConsts {
    public static final OpportunityConsts INSTANCE = new OpportunityConsts();

    public final String API_NAME = Opportunity.sObjectType.getDescribe().getName();

    public final Stage STAGE = new Stage();
    public final Type TYPE = new Type();

    public class Stage {
        public final String CLOSED_WON = 'Closed Won';
        public final String NEGOTIATIONS_L1 = 'Negotiations L1';
        public final String PROPOSAL = 'Proposal';
    }

    public class Type {
        public final String EXISTING_BUSINESS = 'Existing Business';
        public final String NEW_BUSINESS = 'New Business';
    }
}
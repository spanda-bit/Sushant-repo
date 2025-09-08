/**
 * @description       : Stores CS constants, lazy loading approach
 * @author            : Usman
 * @group             :
 * @last modified on  :7-5-2025
 * @last modified by  : Usman
 **/
public class CustomerSegmentConsts {
    public static final CustomerSegmentConsts INSTANCE = new CustomerSegmentConsts();

    public final String API_NAME = Customer_Segmentation__c.sObjectType.getDescribe().getName();

    //public final Stage STAGE = new Stage();
    //public final Type TYPE = new Type();

    /*public class Stage {
        public final String CLOSED_WON = 'Closed Won';
        public final String NEGOTIATIONS_L1 = 'Negotiations L1';
    }

    public class Type {
        public final String EXISTING_BUSINESS = 'Existing Business';
        public final String NEW_BUSINESS = 'New Business';
    }*/
}
public class UnsubscribeController {
    public Boolean optOut { get; set; }
    public Boolean isUnsubscribed { get; set; }
    private String email;
    public String contactId { get; set; }

    public UnsubscribeController() {
        isUnsubscribed = false;
        optOut = true;

        // Get Contact ID from the URL
        contactId = ApexPages.currentPage().getParameters().get('contactId');

        if (contactId != null) {
            try {
                Contact contact = [
                    SELECT Email, Hidden_Prof_Email__c 
                    FROM Contact 
                    WHERE Id = :contactId 
                    LIMIT 1
                ];
                
                email = (contact.Hidden_Prof_Email__c != null && contact.Hidden_Prof_Email__c != '') 
                        ? contact.Hidden_Prof_Email__c 
                        : contact.Email;

                if (email != null) {
                    // Check if the user is already unsubscribed
                    Email_Subscription__c subscription = [
                        SELECT Survey_Opt_out__c 
                        FROM Email_Subscription__c 
                        WHERE Email__c = :email 
                        LIMIT 1
                    ];

                    if (subscription != null && subscription.Survey_Opt_out__c) {
                        isUnsubscribed = true;
                        optOut = true; // Set the checkbox checked by default
                    }
                }

            } catch (QueryException qe) {
                // No subscription record found, the user is still subscribed
            } catch (Exception e) {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Invalid Contact ID.'));
            }
        } else {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'No Contact ID provided.'));
        }
    }

    public void processUnsubscribe() {
        if (email == null) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Email address not found for the provided Contact.'));
            return;
        }

        if (isUnsubscribed) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'You are already unsubscribed.'));
            return;
        }

        if (!optOut) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Please check the box to unsubscribe.'));
            return;
        }

        try {
            Email_Subscription__c subscription;
            try {
                subscription = [
                    SELECT Id, Survey_Opt_out__c 
                    FROM Email_Subscription__c 
                    WHERE Email__c = :email 
                    LIMIT 1
                ];

                subscription.Survey_Opt_out__c = true;
                update subscription;
            } catch (QueryException qe) {
                subscription = new Email_Subscription__c(
                    Email__c = email,
                    Survey_Opt_out__c = true
                );
                insert subscription;
            }

            isUnsubscribed = true;
        } catch (Exception ex) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'An error occurred while updating your preferences. Please try again.'));
        }
    }
}
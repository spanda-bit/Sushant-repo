public class GpCrmI_SelfServePayload {
    
    // if true, the self serve process will update the oppty to trigger the flow that creates que quote and close as won the oppty
    // the true is used for testing purposes
    // if false, it will require a second request to update the oppty (this is the default behavior)
    public Boolean autoUpdate = false; 
    public String clientAppObjectId; // example f38fe347-3714-4a6e-bb2d-b1aad3195d24
    public String accountId;
    public String contactId;
    public String opportunityId;
    public String companyName;
    public String email;
    public String firstName;
    public String lastName;
    public String phoneNumber;
    public String jobFunction;
    public String billingCountry;
    public String billingState;
    public String billingCity;
    public String billingStreet;
    public String billingPostalCode;
    public String currencyIsoCode;
    public String partnerName;
    
    // useful for logging
    public String getAnonimized(){
        JSONGenerator gen = JSON.createGenerator(false);
        gen.writeStartObject();
        if(this.autoUpdate != null) gen.writeBooleanField('autoUpdate', this.autoUpdate);
        if(this.clientAppObjectId != null) gen.writeStringField('clientAppObjectId', this.clientAppObjectId);
        if(this.accountId != null) gen.writeStringField('accountId', this.accountId);
        if(this.contactId != null) gen.writeStringField('contactId', this.contactId);
        if(this.opportunityId != null) gen.writeStringField('opportunityId', this.opportunityId);
        if(this.companyName != null) gen.writeStringField('companyName', '***');
        if(this.email != null) gen.writeStringField('email', '***@***');
        if(this.firstName != null) gen.writeStringField('firstName', this.firstName);
        if(this.lastName != null) gen.writeStringField('lastName', '****');
        if(this.phoneNumber != null) gen.writeStringField('phoneNumber', '***');
        if(this.jobFunction != null) gen.writeStringField('jobFunction', this.jobFunction);
        if(this.billingCountry != null) gen.writeStringField('billingCountry', this.billingCountry);
        if(this.billingState != null) gen.writeStringField('billingState', this.billingState);
        if(this.billingCity != null) gen.writeStringField('billingCity', this.billingCity);
        if(this.billingStreet != null) gen.writeStringField('billingStreet', '***');
        if(this.billingPostalCode != null) gen.writeStringField('billingPostalCode', this.billingPostalCode);
        if(this.currencyIsoCode != null) gen.writeStringField('currencyIsoCode', this.currencyIsoCode);
        if(this.partnerName != null) gen.writeStringField('partnerName', this.partnerName);
        gen.writeEndObject();
        return gen.getAsString();
    }
    
}
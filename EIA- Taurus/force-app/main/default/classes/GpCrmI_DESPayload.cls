public class GpCrmI_DESPayload {
    public String desId;
    public String version;
    public String salutation;
    public String firstName;
    public String lastName;
    public String email;
    public String phone;
    public String role;
    public String company;
    public String size;
    public String industry;
    public String country;
    public Boolean isContractor;
    public Boolean isExistingCustomer;
    public Boolean isKnownVisitor;
    public String leadSource;    
    public Address address;
    public Contact[] contacts;
    public LeadQuestion[] leadQuestions;
    public Meeting[] meetings;
    public MarketingPreference[] marketingPreferences;
    public QuoteInfo quoteinfo;
    
    public class Address {
        public String state;
        public String province;
        public String country;
    }
    
    public class Contact {
        public String id;
        public String firstName;
        public String lastName;
        public String email;
        public String phone;
        public String contactType;
    }
    
    public class LeadQuestion {
        public String id;
        public String question;
        public String answer;
        
    }
    
    public class Meeting {
        public String id;
        public String status;
        public String meetingDate; // 2023-12-28T13:00:00.000Z
        
        public String formattedDate; // Thursday, 28th of December
        public String formattedTime; // 8:00 am EST
        public String startTime; // 8:00 am
        public String endTime; // 9:00 am
        public String timeZone; // -3
        public String[] dialNumbers;
        public String googleCalendarLink;
        public String outlookCalendarLink;
        public String office365CalendarLink;
        public String yahooCalendarLink;
        public String iCalCalendarLink;
        
        public String meetingType;
        public String contactInfo;
        public String meetingLink;
        
    }
    
    public class MarketingPreference {
        public String id;
        public String campaignSource;
        public String campaign;
        public String keyword;
        public String medium;
        public String source;
        public String optin;
    }
    
    public class QuoteInfo {
        public String id; //This ID is quite useless.
        public Service[] services; 
    }
    
    //DES Proposal 
    public class Service {
        public String id;
        public String name;
        public String description;
        public String subtitle;
        public Integer order;
        public Price price;
        public ServiceItem[] items;
    }
    
    public class Price {
    	public String id; //This id is quite useless. No need to store this either in salesforce. 
        public Integer value;
        public String currencyValue;    
    }
    
    // DES Proposal Items
    public class ServiceItem {
        public String name;
    }
    
}
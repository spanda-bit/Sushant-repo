public class GpCrmI_Utils {

    public static String getIsoCodeByCountryName(String countryName) {
        if (countryName == null) return null;
        Schema.DescribeFieldResult fieldResult = User.Countrycode.getDescribe();
        List<Schema.PicklistEntry> pickListValues = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry pickListEntry : pickListValues) {
            // pickListEntry.getLabel() returns the country name
            // pickListEntry.getValue() returns the country code
            if (pickListEntry.getLabel().toLowerCase() == countryName.toLowerCase()) {
                return pickListEntry.getValue();
            }
        }
        return null;
    }
    
    public static String getCountryNameByMsaName(String msaName){
        switch on msaName {
            when 'MSA'{
                return 'United States';
            }
            when 'MSA - Ireland'{
                return 'Ireland';
            }
            when 'MSA - Singapore'{
                return 'Singapore';
            }
            when else{
                return 'Unknown';
            }
        } 
        
    }
    
    // envelopeId is not case sensitive
    public static boolean isValidDocuSignEnvelopeId(String envelopeId){
        // UUID matcher.
        // https://support.docusign.com/s/articles/How-can-find-an-envelope-in-my-account-using-the-envelope-ID?language=en_US
        // https://support.docusign.com/s/articles/How-to-verify-and-understand-the-structure-of-an-envelope-ID-or-other-System-ID?language=en_US
        // 
        // The Envelope ID is a long unique identifier using the following format: 7e5bd754-357b-4f7b-b368-3ec2fc280b56.
        // There is a structure of 8, 4, 4, 4, 12 characters separated by 4 dashes
        // That is a total of 36 characters in length, including the 4 dashes
        // A valid ID contains only the characters 0-9 and A-F (hexadecimal characters)
        
        if (envelopeId == null) return false;
        
        Pattern p = Pattern.compile('[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}');
        Matcher pm = p.matcher(envelopeId.toLowerCase());
        return pm.matches();
    }
    
    public static String getMAContractCountry(String entityCountry){
        if(entityCountry == null) throw new GpCrmI_Exception('Null entity country'); 
        if(entityCountry.toUpperCase() == 'USA'){
            return 'MSA';
        } else if(entityCountry.toUpperCase() == 'IRELAND'){
            return 'MSA - Ireland';
        } else if(entityCountry.toUpperCase() == 'SINGAPORE'){
            return 'MSA - Singapore';
        } else {
            throw new GpCrmI_Exception('Unsupported entity country '+entityCountry);
        }
    }
    
    public static String translateSpecialCharacters(String str){
        if(str == null) return null;
        Map<String,String> m = new Map<String,String>{'á'=>'a', 'ä'=>'a', 'é'=>'e' ,'í'=>'i', 'ó'=>'o', 'ô'=>'o', 'ú'=>'u', 'ü'=>'u', 'ñ'=>'n'};
            String replaced = str; 
        for (String key: m.keyset()){
            replaced =  replaced.replace(key,m.get(key));
        }
        return replaced;
    }
    
    // It validates the right combination between GP Legal Entity, Currency and payment method
    // EIA-5486
    // @param billingEntity - Only "USA", "Ireland" or "Singapore"
    // @param currencyIsoCode - Example "USD"
    // @param paymentMethod - Example "Wire"
    public static void validateCurrencyAndPaymentMethod(Id accountId, String billingEntity, String currencyIsoCode, String paymentMethod){
        if(accountId == null) throw new GpCrmI_Exception('Unable to validate currency and payment method compatibility. The Account id is empty');
        if(billingEntity == null) throw new GpCrmI_Exception('Unable to validate currency and payment method compatibility for the account '+accountId+'. The Billing Entity for the account is empty');
        if(currencyIsoCode == null) throw new GpCrmI_Exception('Unable to validate currency and payment method compatibility for the account '+accountId+'. The Currency for the account is empty');
        if(paymentMethod == null) throw new GpCrmI_Exception('Unable to validate currency and payment method compatibility for the account '+accountId+'. The Payment Method for the account is empty');
        
        // transform to lower case for a safer comparision 
        String bEntity = billingEntity.toLowerCase();
        String cIsoCode = currencyIsoCode.toLowerCase();
        String pMethod = paymentMethod.toLowerCase();
        
        String unsupportedError = 'Unsupported payment method '+paymentMethod+' for currency '+currencyIsoCode+' and billing entity: '+billingEntity;
        if(bEntity == 'usa'){
            if(cIsoCode == 'usd'){
                if(pMethod != 'ach' && pMethod != 'iat' && pMethod != 'wire'){
                    throw new GpCrmI_Exception(unsupportedError+' Supported ones: ACH, IAT or Wire');
                }
            } else if(cIsoCode == 'cad'){
                if(pMethod != 'iat' && pMethod != 'wire'){
                    throw new GpCrmI_Exception(unsupportedError+' Supported ones: IAT or Wire');
                }
            }else{
                throw new GpCrmI_Exception('Unsupported currency '+currencyIsoCode+' for billing entity: '+billingEntity+'. Supported ones: USD or CAD');
            }
        }else if(bEntity == 'ireland'){
            if(cIsoCode == 'eur'){
                if(pMethod != 'sepa' && pMethod != 'wire'){
                    throw new GpCrmI_Exception(unsupportedError+' Supported ones: SEPA or Wire');
                }
            } else if(cIsoCode == 'gbp'){
                if(pMethod != 'bacs' && pMethod != 'wire'){
                    throw new GpCrmI_Exception(unsupportedError+' Supported ones: BACS or Wire');
                }
            }else{
                throw new GpCrmI_Exception('Unsupported currency '+currencyIsoCode+' for billing entity: '+billingEntity+'. Supported ones: EUR or GBP');
            }
        } else if(bEntity == 'singapore'){
            if(cIsoCode == 'usd'){
                if(pMethod != 'wire'){
                    throw new GpCrmI_Exception(unsupportedError+' Supported one: Wire');
                }
            } else if(cIsoCode == 'aud'){
                if(pMethod != 'ddr' && pMethod != 'wire'){
                    throw new GpCrmI_Exception(unsupportedError+' Supported ones: DDR or Wire');
                }
            }else if(cIsoCode == 'sgd'){
                if(pMethod != 'giro' && pMethod != 'wire'){
                    throw new GpCrmI_Exception(unsupportedError+' Supported ones: GIRO or Wire');
                }
            } else if(cIsoCode == 'cny'){
                if(pMethod != 'wire'){
                    throw new GpCrmI_Exception(unsupportedError+' Supported one: Wire');
                }
            } else{
                throw new GpCrmI_Exception('Unsupported currency '+currencyIsoCode+' for billing entity: '+billingEntity+'. Supported ones: USD, AUD, SGD, CNY');
            }
        } else{
            throw new GpCrmI_Exception('Unable to validate currency and payment method. Unsupported billing entity: '+billingEntity);
        }
        
        
    }
    
    public static String getGPLegalEntityFromIsoCode(String currencyIsoCode){
        String value;
        switch on currencyIsoCode{
            when 'USD'{
                value = 'Globalization Partners LLC';  
            }
            when 'AUD'{
                value = 'Globalization Partners Singapore Pte. Ltd.';
            }
            when 'CAD'{
                value = 'Globalization Partners LLC';  
            }
            when 'GBP'{
                value = 'Globalization Partners International Ireland Limited';
            }
            when 'EUR'{
                value = 'Globalization Partners International Ireland Limited';
            }
            when 'SGD'{
                value = 'Globalization Partners Singapore Pte. Ltd.';
            }
            when else {
                value = 'Globalization Partners LLC';  
            }
        }
        return value;
    }
    
}
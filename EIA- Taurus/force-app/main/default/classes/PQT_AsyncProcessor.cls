public class PQT_AsyncProcessor {

    @future
    public static void createLinesAndFinalize(Id quoteId, Id quoteSummaryId, String countryPayMapJSON, Id eorServiceId, Id profId) {
        
        Map<String, PQT_DataWrappers.OptionPropertiesWrapper> countryPayMap = 
            (Map<String, PQT_DataWrappers.OptionPropertiesWrapper>) JSON.deserialize(countryPayMapJSON, Map<String, PQT_DataWrappers.OptionPropertiesWrapper>.class);
        
        PQT_CPQLineCreator creator = new PQT_CPQLineCreator();
        creator.createLines(quoteId, countryPayMap, eorServiceId, profId);
        
      
        //PQT_QuoteResultProcessor.processResultsAndNotify(quoteId, quoteSummaryId);
    }

}
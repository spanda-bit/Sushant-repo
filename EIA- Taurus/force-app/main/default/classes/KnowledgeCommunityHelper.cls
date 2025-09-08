public with sharing class KnowledgeCommunityHelper {
    public class dataCategoryinternalObj{
        @auraEnabled 
        public string categoryName{get;set;}
        @auraEnabled 
        public string devName{get;set;}
        public list<dataCategoryInternalObj> subCategories; 

    }
   
    public static list<schema.dataCategory> getDataCategories(string topvalue){
        map<string, list<schema.DataCategory>> topCategoriesMap = new map<string, list<schema.dataCategory>>();
        List<DescribeDataCategoryGroupStructureResult> describeCategoryStructureResult = KnowledgeDataCategoriesHandler.getDescribeDataCategoryGroupStructureResults();
        for(DescribeDataCategoryGroupStructureResult ares:describeCategoryStructureresult){
            system.debug(aRes.getLabel());
            topCategoriesMap.put(aRes.getName(), aRes.getTopCategories());
        }
        
        system.debug(topCategoriesMap.keyset());
         //system.debug(json.serializePretty(getSubCategoriesRec(topCategoriesMap.get('External'), null)));
         system.debug('--'+json.serializePretty(getCategoryMap(topCategoriesMap.get(topValue), null).keyset()));
        return topCategoriesMap.get(topValue);
        
        
    }
    @auraEnabled 
    public static string[] getDataCategoriesDevName(string theName){
        list<string> toreturn = new list<string>();
        map<string, list<schema.DataCategory>> topCategoriesMap = new map<string, list<schema.dataCategory>>();
        List<DescribeDataCategoryGroupStructureResult> describeCategoryStructureResult = KnowledgeDataCategoriesHandler.getDescribeDataCategoryGroupStructureResults();
        for(DescribeDataCategoryGroupStructureResult ares:describeCategoryStructureresult){
            system.debug(aRes.getLabel());
            topCategoriesMap.put(aRes.getName(), aRes.getTopCategories());
        }
        
        system.debug(topCategoriesMap.keyset());
        map<string,string> internal = new map<string,string>();
        map<string,string> external = new map<string,string>();
         internal = (getSubCategoriesRecdevNames(topCategoriesMap.get('Internal'), null));
         external =(getSubCategoriesRecdevNames(topCategoriesMap.get('External'), null));
         if(internal.containskey(theName)){
            system.debug('0');
            toReturn.add('Internal__c');
            toReturn.add(Internal.get(theName)+'__c');
         }
         else if (external.containskey(theName)){
            system.debug('1');
            toReturn.add('External__c');
            toReturn.add(external.get(theName)+'__c');
         }
         system.debug(toReturn);
         return toReturn;

         
         //system.debug('--'+json.serializePretty(getCategoryMap(topCategoriesMap.get(topValue), null).keyset()));
        //return topCategoriesMap.get(topValue);
        
        
    }
    @auraEnabled 
    public static string getDataCategoriesLabel(string theName){
        string toreturn = '';
        map<string, list<schema.DataCategory>> topCategoriesMap = new map<string, list<schema.dataCategory>>();
        List<DescribeDataCategoryGroupStructureResult> describeCategoryStructureResult = KnowledgeDataCategoriesHandler.getDescribeDataCategoryGroupStructureResults();
        for(DescribeDataCategoryGroupStructureResult ares:describeCategoryStructureresult){
            system.debug(aRes.getLabel());
            topCategoriesMap.put(aRes.getName(), aRes.getTopCategories());
        }
        
        system.debug(topCategoriesMap.keyset());
        map<string,string> internal = new map<string,string>();
        map<string,string> external = new map<string,string>();
         internal = (getSubCategoriesRecdevLabels(topCategoriesMap.get('Internal'), null));
         external =(getSubCategoriesRecdevLabels(topCategoriesMap.get('External'), null));
         if(internal.containskey(theName)){
            system.debug('0');
            //toReturn.add('Internal__c');
            toReturn = Internal.get(theName);
         }
         else if (external.containskey(theName)){
            //system.debug('1');
            //toReturn.add('External__c');
            toReturn= external.get(theName);
         }
         system.debug(toReturn);
         return toReturn;

         
         //system.debug('--'+json.serializePretty(getCategoryMap(topCategoriesMap.get(topValue), null).keyset()));
        //return topCategoriesMap.get(topValue);
        
        
    }

    
    @AuraEnabled
    public static list<string> getAllSubcategoryNames (string topCategory){
        list<string> toReturn = new list<string>();
        map<string, schema.dataCategory> categoryMap = getCategoryMap(getDataCategories('Internal'), null);
        categoryMap.putAll(getcategoryMap(getDataCategories('External'), null));
        if(categoryMap.get(topCategory).getChildCategories()!=null){
            for(Schema.dataCategory aCat:categoryMap.get(topCategory).getChildCategories()){
                toReturn.add(aCat.getName());
            }
        }
        system.debug(json.serializePretty(toReturn));
        return toReturn;
    }
    
    @AuraEnabled
    public static list<dataCategoryinternalObj> getAllSubcategoryData (string topCategory){
        list<dataCategoryinternalObj> toReturn = new list<dataCategoryinternalObj>();
        map<string, schema.dataCategory> categoryMap = getCategoryMap(getDataCategories('Internal'), null);
        categoryMap.putAll(getcategoryMap(getDataCategories('External'), null));
        if(categoryMap.get(topCategory).getChildCategories()!=null){
            for(Schema.dataCategory aCat:categoryMap.get(topCategory).getChildCategories()){
                dataCategoryinternalObj inobj = new dataCategoryinternalObj();
                inobj.categoryName = acat.getLabel();
                inobj.devName =acat.getName();
                toReturn.add(inobj);
            }
        }
        system.debug(json.serializePretty(toReturn));
        return toReturn;
    }
    @AuraEnabled 
    public static list<knowledgeArticleVersion> knowledgeArticlesByActive(){
        return [select id, title, summary, lastPublishedDate from knowledgeArticleVersion where PublishStatus = 'Online' order by lastPublishedDate desc limit 5];
    }
    @AuraEnabled 
    public static list<knowledgeArticleVersion> knowledgeArticlesByRecent(){
        return [select id, title ,summary, lastPublishedDate from knowledgeArticleVersion where PublishStatus = 'Online' order by ArticleCreatedDate desc limit 5];
    }
    @AuraEnabled
    public static list<knowledgeArticleVersion> findKnowledgeArticlesInCategory(string searchkey, string toplevel){
        return [SELECT id, Title,Summary, LastPublishedDate  FROM KnowledgeArticleVersion WHERE PublishStatus='online' and title like'%t%'];
    }
    @AuraEnabled 
    public static list<knowledgeArticleVersion> findKnowledgeArticles(string searchkey){
        string searchstring ='%';
        searchstring = searchstring+searchkey+'%';
        list<knowledgeArticleVersion> theArts = new list<knowledgeArticleVersion>();
        list<topicAssignment> tas = [SELECT id, topic.name, EntityId, entityType from topicAssignment where entitytype ='Knowledge' and topic.name =:searchkey];
        list<string> knowledgeArtIds = new list<string>();
        for(topicAssignment tap:tas){
            knowledgeArtIds.add(tap.entityId);
            system.debug('addedd');
        }

        theArts =  [SELECT id, title, summary, lastPublishedDate  FROM KnowledgeArticleVersion WHERE PublishStatus='online' and (title like:searchstring or id in:knowledgeArtIds)];
        //for(knowledgeArticleVersion kav:findKnowledgeThroughTopic(searchkey)){
           // if(!theArts.contains(kav)){
          //      thearts.add(kav);
         //   }
        //}

       // theArts.addall(findknowledgeThroughTopic(searchKey));
        return theArts;
    }
    public static list<knowledgeArticleversion> findknowledgeThroughTopic(string topic){
        list<topicAssignment> tas = [SELECT id, topic.name, EntityId, entityType from topicAssignment where entitytype ='Knowledge' and topic.name =:topic];
        list<string> knowledgeArtIds = new list<string>();
        for(topicAssignment tap:tas){
            knowledgeArtIds.add(tap.entityId);
            system.debug('addedd');
        }
        list<KnowledgeArticleVersion> toReturn = [select id, title,summary, lastPublishedDate  from KnowledgeArticleVersion where PublishStatus='online' and Id in:knowledgeArtIds];
        
        return toReturn;
    }
    @auraEnabled 
    public static string getKnowledgeCategoryDescription(string categoryname){
        string toReturn='';
        list<knowledgeCategoryDescription__c> ktd =[select id, name, description__c from knowledgeCategoryDescription__c where name =: categoryName];
        if(ktd.size() > 0){
            toReturn = ktd[0].description__c;
        }
        system.debug('called');
        system.debug('toReturn');
        return toReturn;
    }
    @AuraEnabled
    public static list<KnowledgeArticleVersion> KnowledgeArticlesByCategory(string topLevel){
        system.debug(toplevel);
        List<KnowledgeArticleVersion> toReturn = new List<KnowledgeArticleVersion>();
        string datacat = getDataCategoriesDevName(toplevel).size() > 0 ? getDataCategoriesDevName(toplevel)[0] : '';
        string categ =  getDataCategoriesDevName(toplevel).size() > 1 ? getDataCategoriesDevName(toplevel)[1] : '';
        system.debug(categ);
        if(String.isNotBlank(datacat) && String.isNotBlank(categ)){
            string quer='SELECT id,Title, summary, lastPublishedDate  FROM KnowledgeArticleVersion WHERE PublishStatus=\'online\' with DATA CATEGORY '+datacat+' at '+categ;
            system.debug(quer);
            toReturn = database.query(quer);
        }
        //[SELECT id FROM KnowledgeArticleVersion WHERE PublishStatus='online' with DATA CATEGORY Internal__c at Knowledgebase__c];
        return toreturn;
    }
    @AuraEnabled

    public static list<KnowledgeArticleVersion> KnowledgeArticlesByCategorySearch(string topLevel, string searchParam){
        system.debug(toplevel);
        List<KnowledgeArticleVersion> toReturn = new List<KnowledgeArticleVersion>();
        string datacat = getDataCategoriesDevName(toplevel).size() > 0 ? getDataCategoriesDevName(toplevel)[0] : '';
        string categ = getDataCategoriesDevName(toplevel).size() > 1 ? getDataCategoriesDevName(toplevel)[1] : '';
        system.debug(categ);
        string searchstring ='%';
        searchstring = searchstring+searchParam+'%';
        list<topicAssignment> tas = [SELECT id, topic.name, EntityId, entityType from topicAssignment where entitytype ='Knowledge' and topic.name =:searchParam];
        list<string> knowledgeArtIds = new list<string>();
        for(topicAssignment tap:tas){
            knowledgeArtIds.add(tap.entityId);
            system.debug('addedd');
        }
        if(String.isNotBlank(datacat) && String.isNotBlank(categ)){
            string quer='SELECT id,Title, summary, lastPublishedDate  FROM KnowledgeArticleVersion WHERE PublishStatus=\'online\'  and (title like:searchstring  or id in:knowledgeArtIds) with DATA CATEGORY '+datacat+' at '+categ;
            system.debug(quer);
            toReturn = database.query(quer);
        }
        //[SELECT id FROM KnowledgeArticleVersion WHERE PublishStatus='online' with DATA CATEGORY Internal__c at Knowledgebase__c];
        return toreturn;
    }



  
    public static map<string,string> getSubCategoriesRecdevNames(list<schema.dataCategory> categories, map<string,string> myObj){
        if(myObj==null){
            myObj = new map<string,string>();
           
        }
        
        for(Schema.DataCategory adc:categories){
            myobj.put(adc.getName(), adc.getName());
           
            if(adc.getChildCategories()!=null){
                getSubCategoriesRecdevNames(adc.getChildCategories(), myobj);
            }
           
        }
        return myObj;
        
    }
    public static map<string,string> getSubCategoriesRecdevLabels(list<schema.dataCategory> categories, map<string,string> myObj){
        if(myObj==null){
            myObj = new map<string,string>();
           
        }
        
        for(Schema.DataCategory adc:categories){
            myobj.put(adc.getName(), adc.getLabel());
           
            if(adc.getChildCategories()!=null){
                getSubCategoriesRecdevLabels(adc.getChildCategories(), myobj);
            }
           
        }
        return myObj;
        
    }
    public static map<string, schema.dataCategory>  getCategoryMap(list<schema.dataCategory> categories, map<string, schema.dataCategory> dmap){
        if(dmap == null){
            dmap = new map<string, dataCategory>();
        }
        for(Schema.DataCategory adc:categories){
            
            dmap.put(adc.Name, adc);
            if(adc.getChildCategories()!=null){
                getCategoryMap(adc.getChildCategories(), dmap);
            }
            
           
        }
        return dmap;
        
    }
    @AuraEnabled
    public static list<string> getDevName (string topCategory){
        list<string> toReturn = new list<string>();
        map<string, schema.dataCategory> categoryMap = getCategoryMap(getDataCategories(topCategory), null);
        if(categoryMap.get(topCategory).getChildCategories()!=null){
            for(Schema.dataCategory aCat:categoryMap.get(topCategory).getChildCategories()){
                toReturn.add(aCat.getName());
            }
        }
        system.debug(json.serializePretty(toReturn));
        return toReturn;
    }

    @AuraEnabled
    public static List<KB_Quick_Links__c> getCustomSettings(){
        List<KB_Quick_Links__c> kbQuickLinks = new List<KB_Quick_Links__c>();
        kbQuickLinks = [SELECT Id,Title__c,Account_Id_For_URL__c FROM KB_Quick_Links__c];
        if(kbQuickLinks.size() > 0){
           return kbQuickLinks;
        }
        return null;
    }
  
}
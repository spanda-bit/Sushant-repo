public with sharing class TurtlTableRowExtractor {

    public List<List<String>> extractTableContent(String htmlTable) {
        List<List<String>> tableContentList = new List<List<String>>();
        
        // Remove CSS properties from the <td> tags
        //String htmlTable = htmlTable.replaceAll('<td[^>]*>', '<td>');
        // htmlTable = htmlTable.replaceAll('<span[^>]*>', '<span>');
        
        // Extract content between <td> and </td> tags within <tr> tags
        Integer startIndex = htmlTable.indexOf('<tr');
        
        while (startIndex >= 0) {
            Integer endIndex = htmlTable.indexOf('</tr>', startIndex);
            
            if (endIndex >= 0) {
                String trContent = htmlTable.substring(startIndex, endIndex);
                
                List<String> tdTagContent = new List<String>();
                Integer tdStartIndex = trContent.indexOf('<td>');
                
                while (tdStartIndex >= 0) {
                    Integer tdEndIndex = trContent.indexOf('</td>', tdStartIndex);
                    
                    if (tdEndIndex >= 0) {
                        String content = trContent.substring(tdStartIndex + 4, tdEndIndex).trim();
                        tdTagContent.add(content);
                        tdStartIndex = trContent.indexOf('<td>', tdEndIndex);
                    } else {
                        break;
                    }
                }
                
                tableContentList.add(tdTagContent);
                startIndex = htmlTable.indexOf('<tr', endIndex);
            } else {
                break;
            }
        }
        
        return tableContentList;
    }

    public String convertToJson(List<List<String>> contentList) {
        return JSON.serialize(contentList);
    }
}
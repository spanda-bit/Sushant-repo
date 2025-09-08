public class TurtlIntegration {
    public List<String> getFieldsByDocumentType(String docType) {
        List<String> fields = new List<String>{'id', 'trt_Benefits_Internal_ID__c', 'title', 'trt_Generated_Benefits_Document_ID__c', 'trt_Benefits_Generated_url__c',
        'trt_Benefits_Document_Type__c', 'trt_Turtl_Title__c', 'trt_Year__c', 'trt_Month__c', 'trt_version_control_number__c', 'Country_Record__r.Name' // Fields that are in all documents
    };
        // Only Unique fields based on the document type
        if (docType == 'Benefits at a Glance') {
            fields.add('trt_man_ben_quantity__c');
            fields.add('trt_sup_ben_quantity__c');
            fields.add('trt_country_intro_header__c');
            fields.add('trt_country_intro_body__c');
            fields.add('trt_country_heading_blue_box__c');
            fields.add('trt_country_blue_box_facts__c');
            fields.add('trt_man_ben_one_name__c');
            fields.add('trt_man_ben_one_info__c');
            fields.add('trt_man_ben_two_name__c');
            fields.add('trt_man_ben_two_info__c');
            fields.add('trt_man_ben_three_name__c');
            fields.add('trt_man_ben_three_info__c');
            fields.add('trt_man_ben_four_name__c');
            fields.add('trt_man_ben_four_info__c');
            fields.add('trt_man_ben_five_name__c');
            fields.add('trt_man_ben_five_info__c');
            fields.add('trt_man_ben_six_name__c');
            fields.add('trt_man_ben_six_info__c');
            fields.add('trt_sup_ben_caveat__c');
            fields.add('trt_p_sup_ben_one_name__c');
            fields.add('trt_p_sup_ben_one_info__c');
            fields.add('trt_sup_ben_two_name__c');
            fields.add('trt_sup_ben_two_info__c');
            fields.add('trt_sup_ben_three_name__c');
            fields.add('trt_sup_ben_three_info__c');
            fields.add('trt_sup_ben_four_name__c');
            fields.add('trt_sup_ben_four_info__c');
            fields.add('trt_sup_ben_five_name__c');
            fields.add('trt_sup_ben_five_info__c');
            fields.add('trt_ttl_author__c');
            fields.add('trt_man_ben_one_overview__c');
            fields.add('trt_man_ben_one_cost_billing__c');
            fields.add('trt_man_ben_one_pricing_table_bg_array__c');
            fields.add('trt_man_ben_two_overview__c');
            fields.add('trt_man_ben_two_cost_billing__c');
            fields.add('trt_man_ben_two_pricing_table_bg_array__c');
            fields.add('trt_man_ben_three_overview__c');
            fields.add('trt_man_ben_three_cost_billing__c');
            fields.add('trt_man_ben_three_pricing_table_bg_array__c');
            fields.add('trt_man_ben_four_overview__c');
            fields.add('trt_man_ben_four_cost_billing__c');
            fields.add('trt_man_ben_four_pricing_table_bg_array__c');
            fields.add('trt_man_ben_five_overview__c');
            fields.add('trt_man_ben_five_cost_billing__c');
            fields.add('trt_man_ben_five_pricing_table_bg_array__c');
            fields.add('trt_man_ben_six_overview__c');
            fields.add('trt_man_ben_six_cost_billing__c');
            fields.add('trt_man_ben_six_pricing_table_bg_array__c');
            fields.add('trt_sup_ben_one_overview__c');
            fields.add('trt_sup_ben_one_cost_billing__c');
            fields.add('trt_sup_ben_one_pricing_table_bg_array__c');
            fields.add('trt_sup_ben_two_overview__c');
            fields.add('trt_sup_ben_two_cost_billing__c');
            fields.add('trt_sup_ben_two_pricing_table_bg_array__c');
            fields.add('trt_sup_ben_three_overview__c');
            fields.add('trt_sup_ben_three_cost_billing__c');
            fields.add('trt_sup_ben_three_pricing_table_bg_array__c');
            fields.add('trt_sup_ben_four_overview__c');
            fields.add('trt_sup_ben_four_cost_billing__c');
            fields.add('trt_sup_ben_four_pricing_table_bg_array__c');
            fields.add('trt_sup_ben_five_overview__c');
            fields.add('trt_sup_ben_five_cost_billing__c');
            fields.add('trt_sup_ben_five_pricing_table_bg_array__c');
            fields.add('trt_sup_ben_six_overview__c');
            fields.add('trt_sup_ben_six_cost_billing__c');
            fields.add('trt_sup_ben_six_pricing_table_bg_array__c');
        } else if (docType == 'Customer Comparison') {
            fields.add('trt_additional_cov_info__c');
            fields.add('trt_additional_cov_tables_array__c');
            fields.add('trt_p_sup_ben_one_name__c');
            fields.add('trt_p_sup_ben_one_info__c');
            fields.add('trt_p_sup_ben_one_cov_table_array__c');
            fields.add('trt_additional_cov_info_table_one_array__c');
            fields.add('trt_additional_cov_info_table_two_array__c');
            fields.add('trt_additional_cov_info_tab_three_array__c');
            fields.add('trt_sup_ben_one_pricing_info__c');
            fields.add('trt_sup_ben_one_pricing_table_array__c');
            fields.add('trt_sup_ben_one_pack_opt_yes_no__c');
            fields.add('trt_sup_ben_one_pack_opt_plan__c');
            fields.add('trt_sup_ben_one_pack_opt_dep__c');
            fields.add('trt_sup_ben_one_blue_box_head__c');
            fields.add('trt_sup_ben_one_blue_facts__c');
            fields.add('trt_p_sup_ben_one_plan_h_one__c');
            fields.add('trt_p_sup_ben_one_plan_o_one__c');
            fields.add('trt_p_sup_ben_one_plan_h_two__c');
            fields.add('trt_p_sup_ben_one_plan_o_two__c');
            fields.add('trt_p_sup_ben_one_plan_h_three__c');
            fields.add('trt_p_sup_ben_one_plan_o_three__c');
            fields.add('trt_p_sup_ben_one_plan_h_four__c');
            fields.add('trt_p_sup_ben_one_plan_o_four__c');
            fields.add('trt_p_sup_ben_one_plan_h_five__c');
            fields.add('trt_p_sup_ben_one_plan_o_five__c');
            fields.add('trt_p_sup_ben_one_plan_h_six__c');
            fields.add('trt_p_sup_ben_one_plan_o_six__c');
            fields.add('trt_p_sup_ben_one_plan_h_sev__c');
            fields.add('trt_p_sup_ben_one_plan_o_sev__c');
            fields.add('trt_p_sup_ben_one_plan_h_eigh__c');
            fields.add('trt_p_sup_ben_one_plan_o_eigh__c');
            fields.add('trt_p_sup_ben_one_plan_h_nine__c');
            fields.add('trt_p_sup_ben_one_plan_o_nine__c');
            fields.add('trt_ttl_author__c');
        } else if (docType == 'Professional Plan') {
            fields.add('trt_additional_cov_info__c');
            fields.add('trt_additional_cov_tables_array__c');
            fields.add('trt_p_sup_ben_one_name__c');
            fields.add('trt_p_sup_ben_one_name_add_text__c');
            fields.add('trt_p_sup_ben_one_info__c');
            fields.add('trt_p_sup_ben_one_cov_table_array__c');
            fields.add('trt_additional_cov_info_table_one_array__c');
            fields.add('trt_additional_cov_info_table_two_array__c');
            fields.add('trt_additional_cov_info_tab_three_array__c');
            fields.add('trt_p_sup_ben_one_blue_box_h__c');
            fields.add('trt_p_sup_ben_one_blue_facts__c');
            fields.add('trt_p_sup_ben_one_plan_o_one__c');
            fields.add('trt_p_sup_ben_one_plan_h_two__c');
            fields.add('trt_p_sup_ben_one_plan_o_two__c');
            fields.add('trt_p_sup_ben_one_plan_h_three__c');
            fields.add('trt_p_sup_ben_one_plan_o_three__c');
            fields.add('trt_p_sup_ben_one_plan_h_four__c');
            fields.add('trt_p_sup_ben_one_plan_o_four__c');
            fields.add('trt_p_sup_ben_one_plan_h_five__c');
            fields.add('trt_p_sup_ben_one_plan_o_five__c');
            fields.add('trt_p_sup_ben_one_plan_h_six__c');
            fields.add('trt_p_sup_ben_one_plan_o_six__c');
            fields.add('trt_p_sup_ben_one_plan_h_sev__c');
            fields.add('trt_p_sup_ben_one_plan_o_sev__c');
            fields.add('trt_p_sup_ben_one_plan_h_eigh__c');
            fields.add('trt_p_sup_ben_one_plan_o_eigh__c');
            fields.add('trt_p_sup_ben_one_plan_h_nine__c');
            fields.add('trt_p_sup_ben_one_plan_o_nine__c');
            fields.add('trt_ttl_author__c');
            fields.add('trt_p_sup_ben_one_plan_h_one__c');
        }
        return fields;
    }

    public Knowledge__kav getTurtlRecord(String docType, Id recordId) {
        List<String> fields = getFieldsByDocumentType(docType);
        String query = 'SELECT ' + String.join(fields, ',') + ' FROM Knowledge__kav WHERE id = :recordId';
        return Database.query(query);
    }

    public String sendOrUpdateTurtlToExternalService(Id recordId, String sendOrUpdate){

        Knowledge__kav GetDocumentType = [Select id, trt_Benefits_Document_Type__c from Knowledge__kav where id = :recordId];
        Knowledge__kav turtl = getTurtlRecord(GetDocumentType.trt_Benefits_Document_Type__c, recordId);
        Knowledge__kav UpdateTurtlID = new Knowledge__kav(id = turtl.id);

        // Check if the Knowledge has returnedId for Update
        if (sendOrUpdate == 'Update' && String.isBlank(turtl.trt_Generated_Benefits_Document_ID__c))
            return 'Turtl does not have a trt_Generated_Benefits_Document_ID__c: ' + recordId;
            

        // Define field map based on trt_Benefits_Document_Type__c value
        Map<String, Object> fields = new Map<String, Object>();

        switch on turtl.trt_Benefits_Document_Type__c {
            when 'Benefits at a Glance' {
                fields.put('title', turtl.trt_Turtl_Title__c);
                fields.put('man_ben_quantity', turtl.trt_man_ben_quantity__c);
                fields.put('sup_ben_quantity', turtl.trt_sup_ben_quantity__c);
                fields.put('countryname_The_if_applicable', turtl.Country_Record__r.Name);
                fields.put('year', turtl.trt_Year__c);
                fields.put('month', turtl.trt_Month__c);
                fields.put('version_control_number', turtl.trt_version_control_number__c);
                fields.put('country_intro_header', turtl.trt_country_intro_header__c);
                fields.put('country_intro_body', turtl.trt_country_intro_body__c);
                fields.put('country_heading_blue_box', turtl.trt_country_heading_blue_box__c);
                fields.put('country_blue_box_facts', turtl.trt_country_blue_box_facts__c);
                fields.put('man_ben_one_name', turtl.trt_man_ben_one_name__c);
                fields.put('man_ben_one_info', turtl.trt_man_ben_one_info__c);
                fields.put('man_ben_two_name', turtl.trt_man_ben_two_name__c);
                fields.put('man_ben_two_info', turtl.trt_man_ben_two_info__c);
                fields.put('man_ben_three_name', turtl.trt_man_ben_three_name__c);
                fields.put('man_ben_three_info', turtl.trt_man_ben_three_info__c);
                fields.put('man_ben_four_name', turtl.trt_man_ben_four_name__c);
                fields.put('man_ben_four_info', turtl.trt_man_ben_four_info__c);
                fields.put('man_ben_five_name', turtl.trt_man_ben_five_name__c);
                fields.put('man_ben_five_info', turtl.trt_man_ben_five_info__c);
                fields.put('man_ben_six_name', turtl.trt_man_ben_six_name__c);
                fields.put('man_ben_six_info', turtl.trt_man_ben_six_info__c);
                fields.put('sup_ben_caveat', turtl.trt_sup_ben_caveat__c);
                fields.put('sup_ben_one_name', turtl.trt_p_sup_ben_one_name__c);
                fields.put('sup_ben_one_info', turtl.trt_p_sup_ben_one_info__c);
                fields.put('sup_ben_two_name', turtl.trt_sup_ben_two_name__c);
                fields.put('sup_ben_two_info', turtl.trt_sup_ben_two_info__c);
                fields.put('sup_ben_three_name', turtl.trt_sup_ben_three_name__c);
                fields.put('sup_ben_three_info', turtl.trt_sup_ben_three_info__c);
                fields.put('sup_ben_four_name', turtl.trt_sup_ben_four_name__c);
                fields.put('sup_ben_four_info', turtl.trt_sup_ben_four_info__c);
                fields.put('sup_ben_five_name', turtl.trt_sup_ben_five_name__c);
                fields.put('sup_ben_five_info', turtl.trt_sup_ben_five_info__c);
                fields.put('sup_ben_six_name', turtl.trt_man_ben_six_name__c);
                fields.put('sup_ben_six_info', turtl.trt_man_ben_six_info__c);
                fields.put('ttl_author', turtl.trt_ttl_author__c);
                fields.put('title', turtl.title);
                fields.put('man_ben_one_overview', turtl.trt_man_ben_one_overview__c);
                fields.put('man_ben_one_cost_billing', turtl.trt_man_ben_one_cost_billing__c);
                fields.put('man_ben_one_pricing_table_bg', turtl.trt_man_ben_one_pricing_table_bg_array__c);
                fields.put('man_ben_two_overview', turtl.trt_man_ben_two_overview__c);
                fields.put('man_ben_two_cost_billing', turtl.trt_man_ben_two_cost_billing__c);
                fields.put('man_ben_two_pricing_table_bg', turtl.trt_man_ben_two_pricing_table_bg_array__c);
                fields.put('man_ben_three_overview', turtl.trt_man_ben_three_overview__c);
                fields.put('man_ben_three_cost_billing', turtl.trt_man_ben_three_cost_billing__c);
                fields.put('man_ben_three_pricing_table_bg', turtl.trt_man_ben_three_pricing_table_bg_array__c);
                fields.put('man_ben_four_overview', turtl.trt_man_ben_four_overview__c);
                fields.put('man_ben_four_cost_billing', turtl.trt_man_ben_four_cost_billing__c);
                fields.put('man_ben_four_pricing_table_bg', turtl.trt_man_ben_four_pricing_table_bg_array__c);
                fields.put('man_ben_five_overview', turtl.trt_man_ben_five_overview__c);
                fields.put('man_ben_five_cost_billing', turtl.trt_man_ben_five_cost_billing__c);
                fields.put('man_ben_five_pricing_table_bg', turtl.trt_man_ben_five_pricing_table_bg_array__c);
                fields.put('man_ben_six_overview', turtl.trt_man_ben_six_overview__c);
                fields.put('man_ben_six_cost_billing', turtl.trt_man_ben_six_cost_billing__c);
                fields.put('man_ben_six_pricing_table_bg', turtl.trt_man_ben_six_pricing_table_bg_array__c);
                fields.put('sup_ben_one_overview', turtl.trt_sup_ben_one_overview__c);
                fields.put('sup_ben_one_cost_billing', turtl.trt_sup_ben_one_cost_billing__c);
                fields.put('sup_ben_one_pricing_table_bg', turtl.trt_sup_ben_one_pricing_table_bg_array__c);
                fields.put('sup_ben_two_overview', turtl.trt_sup_ben_two_overview__c);
                fields.put('sup_ben_two_cost_billing', turtl.trt_sup_ben_two_cost_billing__c);
                fields.put('sup_ben_two_pricing_table_bg', turtl.trt_sup_ben_two_pricing_table_bg_array__c);
                fields.put('sup_ben_three_overview', turtl.trt_sup_ben_three_overview__c);
                fields.put('sup_ben_three_cost_billing', turtl.trt_sup_ben_three_cost_billing__c);
                fields.put('sup_ben_three_pricing_table_bg', turtl.trt_sup_ben_three_pricing_table_bg_array__c);
                fields.put('sup_ben_four_overview', turtl.trt_sup_ben_four_overview__c);
                fields.put('sup_ben_four_cost_billing', turtl.trt_sup_ben_four_cost_billing__c);
                fields.put('sup_ben_four_pricing_table_bg', turtl.trt_sup_ben_four_pricing_table_bg_array__c);
                fields.put('sup_ben_five_overview', turtl.trt_sup_ben_five_overview__c);
                fields.put('sup_ben_five_cost_billing', turtl.trt_sup_ben_five_cost_billing__c);
                fields.put('sup_ben_five_pricing_table_bg', turtl.trt_sup_ben_five_pricing_table_bg_array__c);
                fields.put('sup_ben_six_overview', turtl.trt_sup_ben_six_overview__c);
                fields.put('sup_ben_six_cost_billing', turtl.trt_sup_ben_six_cost_billing__c);
                fields.put('sup_ben_six_pricing_table_bg', turtl.trt_sup_ben_six_pricing_table_bg_array__c);
            }
            when 'Customer Comparison' {
                fields.put('title', turtl.trt_Turtl_Title__c);
                fields.put('countryname_The_if_applicable', turtl.Country_Record__r.Name);
                fields.put('year', turtl.trt_Year__c);
                fields.put('month', turtl.trt_Month__c);
                fields.put('version_control_number', turtl.trt_version_control_number__c);
                fields.put('additional_cov_info', turtl.trt_additional_cov_info__c);
                if(turtl.trt_additional_cov_info__c == 'yes') {
                fields.put('additional_cov_tables', turtl.trt_additional_cov_tables_array__c);}
                //fields.put('additional_cov_tables', turtl.trt_additional_cov_tables_array__c);
                fields.put('sup_ben_one_name', turtl.trt_p_sup_ben_one_name__c);
                fields.put('sup_ben_one_info', turtl.trt_p_sup_ben_one_info__c);
                fields.put('sup_ben_one_cov_table', turtl.trt_p_sup_ben_one_cov_table_array__c);
                fields.put('additional_cov_info_table_one', turtl.trt_additional_cov_info_table_one_array__c);
                fields.put('additional_cov_info_table_two', turtl.trt_additional_cov_info_table_two_array__c);
                fields.put('additional_cov_info_table_thre', turtl.trt_additional_cov_info_tab_three_array__c);
                fields.put('sup_ben_one_pricing_info', turtl.trt_sup_ben_one_pricing_info__c);
                fields.put('sup_ben_one_pricing_table', turtl.trt_sup_ben_one_pricing_table_array__c);
                fields.put('sup_ben_one_pack_opt_yes_no', turtl.trt_sup_ben_one_pack_opt_yes_no__c);
                fields.put('sup_ben_one_pack_opt_plan', turtl.trt_sup_ben_one_pack_opt_plan__c);
                fields.put('sup_ben_one_pack_opt_dep', turtl.trt_sup_ben_one_pack_opt_dep__c);
                fields.put('sup_ben_one_blue_box_head', turtl.trt_sup_ben_one_blue_box_head__c);
                fields.put('sup_ben_one_blue_facts', turtl.trt_sup_ben_one_blue_facts__c);
                fields.put('sup_ben_one_plan_heading_one', turtl.trt_p_sup_ben_one_plan_h_one__c);
                fields.put('sup_ben_one_planoverview_one', turtl.trt_p_sup_ben_one_plan_o_one__c);
                fields.put('sup_ben_one_plan_heading_two', turtl.trt_p_sup_ben_one_plan_h_two__c);
                fields.put('sup_ben_one_planoverview_two', turtl.trt_p_sup_ben_one_plan_o_two__c);
                fields.put('sup_ben_one_plan_heading_three', turtl.trt_p_sup_ben_one_plan_h_three__c);
                fields.put('sup_ben_one_planoverview_three', turtl.trt_p_sup_ben_one_plan_o_three__c);
                fields.put('sup_ben_one_plan_heading_four', turtl.trt_p_sup_ben_one_plan_h_four__c);
                fields.put('sup_ben_one_planoverview_four', turtl.trt_p_sup_ben_one_plan_o_four__c);
                fields.put('sup_ben_one_plan_heading_five', turtl.trt_p_sup_ben_one_plan_h_five__c);
                fields.put('sup_ben_one_planoverview_five', turtl.trt_p_sup_ben_one_plan_o_five__c);
                fields.put('sup_ben_one_plan_heading_six', turtl.trt_p_sup_ben_one_plan_h_six__c);
                fields.put('sup_ben_one_planoverview_six', turtl.trt_p_sup_ben_one_plan_o_six__c);
                fields.put('sup_ben_one_plan_heading_sev', turtl.trt_p_sup_ben_one_plan_h_sev__c);
                fields.put('sup_ben_one_planoverview_sev', turtl.trt_p_sup_ben_one_plan_o_sev__c);
                fields.put('sup_ben_one_plan_heading_eigh', turtl.trt_p_sup_ben_one_plan_h_eigh__c);
                fields.put('sup_ben_one_planoverview_eigh', turtl.trt_p_sup_ben_one_plan_o_eigh__c);
                fields.put('sup_ben_one_plan_heading_nine', turtl.trt_p_sup_ben_one_plan_h_nine__c);
                fields.put('sup_ben_one_planoverview_nine', turtl.trt_p_sup_ben_one_plan_o_nine__c);
                fields.put('ttl_author', turtl.trt_ttl_author__c);
            }
            when 'Professional Plan' {
               fields.put('title', turtl.trt_Turtl_Title__c);
                fields.put('countryname_The_if_applicable', turtl.Country_Record__r.Name);
                fields.put('year', turtl.trt_Year__c);
                fields.put('month', turtl.trt_Month__c);
                fields.put('version_control_number', turtl.trt_version_control_number__c);
                fields.put('additional_cov_info', turtl.trt_additional_cov_info__c);
                if(turtl.trt_additional_cov_info__c == 'yes') {
                fields.put('additional_cov_tables', turtl.trt_additional_cov_tables_array__c);}
                if(turtl.trt_p_sup_ben_one_name_add_text__c == null) {
                fields.put('p_sup_ben_one_name', (turtl.trt_p_sup_ben_one_name__c));
                }
                else
                {
                fields.put('p_sup_ben_one_name', (turtl.trt_p_sup_ben_one_name__c +' '+ turtl.trt_p_sup_ben_one_name_add_text__c));}
                fields.put('p_sup_ben_one_info', turtl.trt_p_sup_ben_one_info__c);
                fields.put('p_sup_ben_one_cov_table', turtl.trt_p_sup_ben_one_cov_table_array__c);
                fields.put('additional_cov_info_table_one', turtl.trt_additional_cov_info_table_one_array__c);
                fields.put('additional_cov_info_table_two', turtl.trt_additional_cov_info_table_two_array__c);
                fields.put('additional_cov_info_table_thre', turtl.trt_additional_cov_info_tab_three_array__c);
                fields.put('p_sup_ben_one_blue_box_h', turtl.trt_p_sup_ben_one_blue_box_h__c);
                fields.put('p_sup_ben_one_blue_facts', turtl.trt_p_sup_ben_one_blue_facts__c);
                fields.put('p_sup_ben_one_plan_h_one', turtl.trt_p_sup_ben_one_plan_h_one__c);
                fields.put('p_sup_ben_one_plan_o_one', turtl.trt_p_sup_ben_one_plan_o_one__c);
                fields.put('p_sup_ben_one_plan_h_two', turtl.trt_p_sup_ben_one_plan_h_two__c);
                fields.put('p_sup_ben_one_plan_o_two', turtl.trt_p_sup_ben_one_plan_o_two__c);
                fields.put('p_sup_ben_one_plan_h_three', turtl.trt_p_sup_ben_one_plan_h_three__c);
                fields.put('p_sup_ben_one_plan_o_three', turtl.trt_p_sup_ben_one_plan_o_three__c);
                fields.put('p_sup_ben_one_plan_h_four', turtl.trt_p_sup_ben_one_plan_h_four__c);
                fields.put('p_sup_ben_one_plan_o_four', turtl.trt_p_sup_ben_one_plan_o_four__c);
                fields.put('p_sup_ben_one_plan_h_five', turtl.trt_p_sup_ben_one_plan_h_five__c);
                fields.put('p_sup_ben_one_plan_o_five', turtl.trt_p_sup_ben_one_plan_o_five__c);
                fields.put('p_sup_ben_one_plan_h_six', turtl.trt_p_sup_ben_one_plan_h_six__c);
                fields.put('p_sup_ben_one_plan_o_six', turtl.trt_p_sup_ben_one_plan_o_six__c);
                fields.put('p_sup_ben_one_plan_h_sev', turtl.trt_p_sup_ben_one_plan_h_sev__c);
                fields.put('p_sup_ben_one_plan_o_sev', turtl.trt_p_sup_ben_one_plan_o_sev__c);
                fields.put('p_sup_ben_one_plan_h_eigh', turtl.trt_p_sup_ben_one_plan_h_eigh__c);
                fields.put('p_sup_ben_one_plan_o_eigh', turtl.trt_p_sup_ben_one_plan_o_eigh__c);
                fields.put('p_sup_ben_one_plan_h_nine', turtl.trt_p_sup_ben_one_plan_h_nine__c);
                fields.put('p_sup_ben_one_plan_o_nine', turtl.trt_p_sup_ben_one_plan_o_nine__c);
                fields.put('ttl_author', turtl.trt_ttl_author__c);
            }
         
        }
        
        Map<String, Object> requestBody = new Map<String, Object>{
            'docId' => turtl.trt_Benefits_Internal_ID__c,
            'fields' => fields
        };

        System.debug('Keys: '+requestBody.get('docId'));

        if(sendOrUpdate == 'Send')
            return sendTurtlToExternalService(requestBody, UpdateTurtlID);         
        else if(sendOrUpdate == 'Update')
            return updateTurtlInExternalService(requestBody, turtl);
        
        return null;

    }

    public String sendTurtlToExternalService(Map<String, Object> requestBody, Knowledge__kav UpdateTurtlID) {
        
        system.debug('sendTurtlToExternalService requestBody value: '+requestBody);

        // Named credentials here 
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:Turtl/api/v1/personalizations/');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        
        req.setBody(JSON.serialize(requestBody));

        // Request
        Http http = new Http();
        HttpResponse res;
        try {
            res = http.send(req);
            // Response - If 201 OK, If other not ok 
            if (res.getStatusCode() == 201) {
                Map<String, Object> response = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                // Here I should receive id to store it in record for next update. 
                if (response.containsKey('id')) {
                    UpdateTurtlID.trt_Generated_Benefits_Document_ID__c = (String) response.get('id');
                }
                if (response.containsKey('url')) {
                    UpdateTurtlID.trt_Benefits_Generated_url__c = (String) response.get('url');
                }
            } else {
                return 'Error: ' + res.getStatus();
            } // Catch exception for Flow
        } catch (Exception e) {
            return 'Failed to call the external service: ' + e.getMessage();
        }

        // Save the ID.
        try {
            update UpdateTurtlID;
        } catch (DmlException e) {
            return 'Failed to save the ID: ' + e.getMessage();
        }
        
        return 'Success';
    }

    public String updateTurtlInExternalService(Map<String, Object> requestBody, Knowledge__kav turtl) {
        
        system.debug('updateTurtlInExternalService requestBody value: '+requestBody);

        // Named credentials here 
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:Turtl/api/v1/personalizations/' + turtl.trt_Generated_Benefits_Document_ID__c);
        req.setMethod('PUT');
        req.setHeader('Content-Type', 'application/json');

        req.setBody(JSON.serialize(requestBody));

        //  Request send
        Http http = new Http();
        try {
            HttpResponse res = http.send(req);
            // Response - If 200 OK, If other not ok 
            if (res.getStatusCode() != 200) {
                return 'Error: ' + res.getStatus();
            }
        } catch (Exception e) {
            return 'Failed to call the external service: ' + e.getMessage();
        }

        return 'Success';
    }
      
}
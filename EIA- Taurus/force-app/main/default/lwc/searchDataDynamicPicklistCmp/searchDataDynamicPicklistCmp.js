/**
 * @description : LWC component display dynamic picksit where you can search picklist options, also it reusable and dynamic so you can pass object
 * api name, fields and filter conditions to quesry the object records to show as picklist option and then user can search in those options.
 * @param : searchKey, objectApiName, fieldsToQuery, filterCondition, pickListLabel (pass Label without 'select'), displayField
 * @important : make sure you pass the Id and Name field to query as it is used to display the picklist options.
  */
import { LightningElement, api } from 'lwc';
import searchData from '@salesforce/apex/searchDataDynamicPicklistCmpController.searchData';
import getData from '@salesforce/apex/searchDataDynamicPicklistCmpController.getData';
export default class SearchDataDynamicPicklistCmp extends LightningElement {
    searchKey = '';
    selectedId = '';
    dataOptions = [];
    dataList = [];
    showOptions = false;
    inputLabel;
    inputPlaceHolder;
    @api objectApiName;
    @api fields;
    @api filterCondition;
    @api pickListLabel;
    @api displayField = 'Name'; //default value is Name

    //get picklist option label dynamicly as per displayField value
    get countriesWithDisplayValue() {
        return this.getCountriesWithDisplayValue();
    }

    connectedCallback(){
        //prepare picklist lable and placeholder
        this.inputLabel = 'Select '+this.pickListLabel;
        this.inputPlaceHolder = 'Search '+this.pickListLabel+'...';
    }
    //get object records
    handleGetCountry(){
        if(this.searchKey){
            this.handleShowOptions();//show options
        }
        else{
            getData({objectApiName: this.objectApiName, fieldsToQuery: this.fields, filterCondition: this.filterCondition, searchField: this.displayField})
            .then(result => {
                this.dataList = result;
                this.dataOptions = this.dataList;
                this.handleShowOptions();//show options
            })
            .catch(error => {
                console.error(error);
            });
        }
    }
    //search object records
    handleSearch(event) {
        this.selectedId = '';
        this.searchKey = event.target.value;
        if(this.searchKey){
            searchData({ searchKey: this.searchKey, objectApiName: this.objectApiName, fieldsToQuery: this.fields,
                filterCondition: this.filterCondition, searchField: this.displayField })
            .then(result => {
                if(result.length === 0){
                    this.dataOptions = [{Id: 'No_results', [this.displayField]: 'No results found'}];
                }
                else{
                    this.dataOptions = result;
                }
                this.handleShowOptions();
                console.log(JSON.stringify(this.dataOptions));
            })
            .catch(error => {
                console.error(error);
            });
        }
        else{
            //if search key is empty then show all records
            this.dataOptions = this.dataList;
            this.handleShowOptions();
            this.handleClearSelectionEvent();
        }
    }
    //handle data selection
    handleSelect(event) {
        const selectedId = event.currentTarget.dataset.id;
        const selectedValue = event.currentTarget.dataset.name;
        this.searchKey = selectedValue;
        this.selectedId = selectedId;
        // Fire event to parent
        this.handleDispatchEvent();
    }
    //fire event to parent component with selected record
    handleDispatchEvent(){
        let dataSelectRecord;
        for(let i =0; i<this.dataOptions.length; i++){
            if(this.dataOptions[i].Id === this.selectedId){
                dataSelectRecord = this.dataOptions[i];
            }
        }
        const dispatchEvent = new CustomEvent('dataselectedevent', {
            detail: { data: dataSelectRecord }
        });
        this.dispatchEvent(dispatchEvent);
        //hide option list
        this.handleHideOptionList();
    }
    //fire event to parent on selection is clread
    handleClearSelectionEvent(){
        this.dispatchEvent(new CustomEvent('dataclearevent', {}));
    }
    //show dynamic picklist option label
    getCountriesWithDisplayValue() {
        return this.dataOptions.map(dataValue => {
            return {
                Id: dataValue.Id,
                displayValue: dataValue[this.displayField]
            };
        });
    }
    //clear selection
    clearSelection() {
        this.selectedId = '';
        this.searchKey = '';
        this.handleClearSelectionEvent();
    }
    //hide picklist options
    handleHideOptionList(){
        this.showOptions = false;
    }
    //show picklist options
    handleShowOptions(){
        this.showOptions = true;
    }
}
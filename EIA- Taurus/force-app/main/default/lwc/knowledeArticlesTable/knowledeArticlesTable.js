import { LightningElement, api, track } from 'lwc';
import getArticles from '@salesforce/apex/KnowledgeCommunityHelper.KnowledgeArticlesByCategory';

const columns = [
    { label: 'Title', fieldName: 'accountIdForURL', type: 'url', typeAttributes: { label: { fieldName: 'Title' }, target: '_self' }, sortable: "true" },
    { label: 'Summary', fieldName:'Summary', sortable: "true"},
    
    { label: 'Last Published Date', fieldName:'LastPublishedDate', sortable: "true"},
    
];


export default class KnowledeArticlesTable extends LightningElement {
    pageSizeOptions = [25, 50, 75, 100]; //Page size options
    records = []; //All records available in the data table
    columns = []; //columns information available in the data table
    totalRecords = 0; //Total no.of records
    pageSize; //No.of records to be displayed per page
    totalPages; //Total no.of pages
    pageNumber = 1; //Page number    
    recordsToDisplay = []; //Records to be displayed on the page
    
    @track renderTable=false;
    @track data =[];
    @track sortBy;
    @track sortDirection;


    _keyvalue
    @api 
    get keyvalue () {
        return this._keyvalue;
    }
    
    set keyvalue(value) {
        this._keyvalue=value;
       this.connectedCallback();
    } 
    columns = columns;
    @api thecategory;
    connectedCallback(){

        getArticles({topLevel:this._keyvalue}).then(response=>{
            if(response[0]){
                let accountContractArray = [];
                //add each row data in array using for loop
                response.forEach(accountContract => {
                    let accountContractRow = {};
                    accountContractRow.Summary = accountContract.Summary;
                    accountContractRow.LastPublishedDate=accountContract.LastPublishedDate;
                    accountContractRow.Title = accountContract.Title;
                    accountContractRow.accountIdForURL = '/' + accountContract.Id;  //This field will be used for navigation to the account
                    //You can add rest of the fields in similar way.
                    //push row into array
                    accountContractArray.push(accountContractRow);
                });
                //assign the array to variable which will store data to be shown in the datatable
                //this.accountContractData = accountContractArray;

                this.data=accountContractArray;;
                this.renderTable=true;
                this.records = accountContractArray;
                this.totalRecords = response.length; // update total records count                 
                this.pageSize = this.pageSizeOptions[0]; //set pageSize with default value as first option
                this.paginationHelper(); // call helper menthod to update pagination logic 
                
            }
            else{
                this.renderTable=false;
            }   
        });
    }

    handleChange(event){
        alert('triggered');
        this.thecategory=event.detail.message;

        this.connectedCallback();
    }
    
        // JS Properties 
    
        get bDisableFirst() {
            return this.pageNumber == 1;
        }
        get bDisableLast() {
            return this.pageNumber == this.totalPages;
        }
        // connectedCallback method called when the element is inserted into a document
        
        handleRecordsPerPage(event) {
            this.pageSize = event.target.value;
            this.paginationHelper();
        }
        previousPage() {
            this.pageNumber = this.pageNumber - 1;
            this.paginationHelper();
        }
        nextPage() {
            this.pageNumber = this.pageNumber + 1;
            this.paginationHelper();
        }
        firstPage() {
            this.pageNumber = 1;
            this.paginationHelper();
        }
        lastPage() {
            this.pageNumber = this.totalPages;
            this.paginationHelper();
        }
        // JS function to handel pagination logic 
        paginationHelper() {
            this.recordsToDisplay = [];
            // calculate total pages
            this.totalPages = Math.ceil(this.totalRecords / this.pageSize);
            // set page number 
            if (this.pageNumber <= 1) {
                this.pageNumber = 1;
            } else if (this.pageNumber >= this.totalPages) {
                this.pageNumber = this.totalPages;
            }
            // set records to display on current page 
            for (let i = (this.pageNumber - 1) * this.pageSize; i < this.pageNumber * this.pageSize; i++) {
                if (i === this.totalRecords) {
                    break;
                }
                this.recordsToDisplay.push(this.records[i]);
            }
        }
        handleRecordsPerPage(event) {
            this.pageSize = event.target.value;
            this.paginationHelper();
        }
        previousPage() {
            this.pageNumber = this.pageNumber - 1;
            this.paginationHelper();
        }
        nextPage() {
            this.pageNumber = this.pageNumber + 1;
            this.paginationHelper();
        }
        firstPage() {
            this.pageNumber = 1;
            this.paginationHelper();
        }
        lastPage() {
            this.pageNumber = this.totalPages;
            this.paginationHelper();
        }
        // JS function to handel pagination logic 
        paginationHelper() {
            this.recordsToDisplay = [];
            // calculate total pages
            this.totalPages = Math.ceil(this.totalRecords / this.pageSize);
            // set page number 
            if (this.pageNumber <= 1) {
                this.pageNumber = 1;
            } else if (this.pageNumber >= this.totalPages) {
                this.pageNumber = this.totalPages;
            }
            // set records to display on current page 
            for (let i = (this.pageNumber - 1) * this.pageSize; i < this.pageNumber * this.pageSize; i++) {
                if (i === this.totalRecords) {
                    break;
                }
                this.recordsToDisplay.push(this.records[i]);
            }
        }
		
    doSorting(event) {
        this.sortBy = event.detail.fieldName;
        this.sortDirection = event.detail.sortDirection;
        this.sortData(this.sortBy, this.sortDirection);
    }

    sortData(fieldname, direction) {
        let parseData = JSON.parse(JSON.stringify(this.recordsToDisplay));
        if(fieldname == 'accountIdForURL'){
            fieldname = 'Title';
        }
        // Return the value stored in the field
        let keyValue = (a) => {
            return a[fieldname];
        };
        // cheking reverse direction
        let isReverse = direction === 'asc' ? 1: -1;
        // sorting data
        parseData.sort((x, y) => {
            x = keyValue(x) ? keyValue(x) : ''; // handling null values
            y = keyValue(y) ? keyValue(y) : '';
            // sorting values based on direction
            return isReverse * ((x > y) - (y > x));
        });
        this.recordsToDisplay = parseData;
    }  
}
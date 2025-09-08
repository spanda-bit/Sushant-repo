import getSubCategories from '@salesforce/apex/KnowledgeCommunityHelper.getAllSubcategoryNames';
import getAllSubcategoryData from '@salesforce/apex/KnowledgeCommunityHelper.getAllSubcategoryData';
import getSearchArticles from '@salesforce/apex/KnowledgeCommunityHelper.findKnowledgeArticles';
import getSearchArticlesCat from '@salesforce/apex/KnowledgeCommunityHelper.KnowledgeArticlesByCategorySearch';
import { LightningElement, track, api } from 'lwc';

const columns = [
    { label: 'Title', fieldName: 'accountIdForURL', type: 'url', typeAttributes: { label: { fieldName: 'Title' }, target: '_self' }, sortable: "true" },
    { label: 'Summary', fieldName: 'Summary', sortable: "true" },
    { label: 'Last Published Date', fieldName: 'LastPublishedDate', sortable: "true" },
];

export default class KnowledgeCommunityTabs extends LightningElement {
    pageSizeOptions = [25, 50, 75, 100]; //Page size options
    records = []; //All records available in the data table
    columns = []; //columns information available in the data table
    totalRecords = 0; //Total no.of records
    pageSize; //No.of records to be displayed per page
    totalPages; //Total no.of pages
    pageNumber = 1; //Page number    
    recordsToDisplay = []; //Records to be displayed on the page
    boxElement;
    limitedSearch;
    searchstring;
    footerRender;
    categoryLabelMap = [];    
    noSearchResultFound = false;
    columns = columns;
    cardTitle = '';
    previousCat;
    isBackButton = false;  
    hierarchycatlist = [];  
    hierarchycatLabelList = [];
    @track renderSearchTable = false;
    @track currectCategoryLabel;
    @track currentCatLabel;
    @track wrapped_records;
    @track sortBy;
    @track sortDirection;
    @api currentCat;


    connectedCallback() {
        this.categoryLabelMap = [];
        if (this.currentCat == undefined) {

            this.wrapped_records = ['Internal', 'External'];
            this.footerRender = true;
        }
        else {

            getSubCategories({ topCategory: this.currentCat }).then(response => {
                if (response[0]) {

                    this.wrapped_records = response;
                    this.footerRender = true;
                }
                else {
                    this.wrapped_records = [this.currentCat];
                    this.footerRender = false;
                }
            })

        }

        getAllSubcategoryData({ topCategory: 'Internal' }).then(response => {
            if (response[0]) {
                this.categoryLabelMap = [...this.categoryLabelMap, ...response];
            }
        })
        getAllSubcategoryData({ topCategory: 'External' }).then(response => {
            if (response[0]) {
                this.categoryLabelMap = [...this.categoryLabelMap, ...response];
            }
        })

        if (this.previousCat != this.currentCat) {
            this.searchstring = '';
            this.renderSearchTable = false;
            this.noSearchResultFound = false;
        }

    }
    handleUpdateSearchstring(event) {
        this.searchstring = event.detail.value;

    }
    toggleStatus(event) {
        this.limitedSearch = event.target.checked;
    }


    searchArticles() {
        if (!this.limitedSearch) {
            getSearchArticles({ searchkey: this.searchstring }).then(response => {
                if (response[0]) {
                    this.cardTitle = '';
                    let accountContractArray = [];
                    //add each row data in array using for loop
                    response.forEach(accountContract => {
                        let accountContractRow = {};
                        accountContractRow.Summary = accountContract.Summary;
                        accountContractRow.LastPublishedDate = accountContract.LastPublishedDate;
                        accountContractRow.Title = accountContract.Title;
                        accountContractRow.accountIdForURL = '/' + accountContract.Id;  //This field will be used for navigation to the account
                        //You can add rest of the fields in similar way.
                        //push row into array
                        accountContractArray.push(accountContractRow);
                    });
                    //assign the array to variable which will store data to be shown in the datatable
                    //this.accountContractData = accountContractArray;

                    this.recordsToDisplay = accountContractArray;;

                    this.renderSearchTable = true;
                    this.cardTitle = 'Found results related to "' + this.searchstring + '"';
                    this.records = accountContractArray;
                    this.totalRecords = response.length; // update total records count                 
                    this.pageSize = this.pageSizeOptions[0]; //set pageSize with default value as first option
                    this.paginationHelper(); // call helper menthod to update pagination logic 
                    this.noSearchResultFound = false;

                }
                else {

                    this.noSearchResultFound = true;
                    this.cardTitle = 'No Search Result Found related to "' + this.searchstring + '"';

                    this.renderSearchTable = false;
                }
            })
        }
        else {
            getSearchArticlesCat({ searchParam: this.searchstring, topLevel: this.currentCat }).then(response => {
                if (response[0]) {
                    this.cardTitle = '';
                    let accountContractArray = [];
                    //add each row data in array using for loop
                    response.forEach(accountContract => {
                        let accountContractRow = {};
                        accountContractRow.Summary = accountContract.Summary;
                        accountContractRow.LastPublishedDate = accountContract.LastPublishedDate;
                        accountContractRow.Title = accountContract.Title;
                        accountContractRow.accountIdForURL = '/' + accountContract.Id;  //This field will be used for navigation to the account
                        //You can add rest of the fields in similar way.
                        //push row into array
                        accountContractArray.push(accountContractRow);
                    });
                    //assign the array to variable which will store data to be shown in the datatable
                    //this.accountContractData = accountContractArray;

                    this.recordsToDisplay = accountContractArray;
                    this.cardTitle = 'Found results related to "' + this.searchstring + '"';
                    this.renderSearchTable = true;
                    this.records = accountContractArray;
                    this.totalRecords = response.length; // update total records count                 
                    this.pageSize = this.pageSizeOptions[0]; //set pageSize with default value as first option
                    this.paginationHelper(); // call helper menthod to update pagination logic 

                }
                else {
                    this.noSearchResultFound = true;
                    this.cardTitle = 'No Search Result Found related to "' + this.searchstring + '"';
                    this.renderSearchTable = false;
                }
            })
        }
    }
    handleSelection(event) {
        if (event.detail.message == 'Internal' || event.detail.message == 'External') {
            this.currentCatLabel = event.detail.message;
        } else {
            const result = this.categoryLabelMap.filter((categoryLabelName) => categoryLabelName.devName == event.detail.message);
            if (result[0]) {
                this.currentCatLabel = result[0].categoryName;
            }
        }  

        if(!event.detail.displayName) this.hierarchycatlist = [];
        if(!event.detail.displayName) this.hierarchycatLabelList = [];
        this.hierarchycatlist.push(event.detail.message);
        this.hierarchycatLabelList.push(event.detail.displayName ? event.detail.displayName : this.currentCatLabel); 
        this.isBackButton = event.detail.displayName ? true : false;
        this.previousCat = this.currentCat;
        this.currentCat = event.detail.message;
        this.currectCategoryLabel = event.detail.displayName;
        this.connectedCallback();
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
        if (fieldname == 'accountIdForURL') {
            fieldname = 'Title';
        }
        // Return the value stored in the field
        let keyValue = (a) => {
            return a[fieldname];
        };
        // cheking reverse direction
        let isReverse = direction === 'asc' ? 1 : -1;
        // sorting data
        parseData.sort((x, y) => {
            x = keyValue(x) ? keyValue(x) : ''; // handling null values
            y = keyValue(y) ? keyValue(y) : '';
            // sorting values based on direction
            return isReverse * ((x > y) - (y > x));
        });
        this.recordsToDisplay = parseData;
    }

    handleBackButton(){        
        this.hierarchycatlist.pop();
        this.hierarchycatLabelList.pop();
        this.currentCat =  this.topCategoryVal;
        this.isBackButton = this.hierarchycatlist.length > 1;
        if(this.isBackButton){
            this.currectCategoryLabel = this.topCategoryLabelVal;
            this.currentCatLabel = undefined;
        }else{
            this.currentCatLabel = this.topCategoryLabelVal;
            this.currectCategoryLabel = undefined;
        } 
        this.connectedCallback();
    }

    get topCategoryVal(){
        return this.hierarchycatlist?.at(this.hierarchycatlist.length - 1);
    }

    get topCategoryLabelVal(){
        return this.hierarchycatLabelList?.at(this.hierarchycatLabelList.length - 1);
    }
}
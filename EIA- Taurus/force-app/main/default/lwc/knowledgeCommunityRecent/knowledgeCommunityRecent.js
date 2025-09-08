import { LightningElement, api, track } from 'lwc';
import getArticles from '@salesforce/apex/KnowledgeCommunityHelper.knowledgeArticlesByRecent';

const columns = [ 
    { label: 'Article Title', fieldName: 'accountIdForURL', type: 'url', typeAttributes: { label: { fieldName: 'Title' }, target: '_self' } } 
];


export default class knowledgeCommunityRecent extends LightningElement {

    @track data =[];
    columns = columns;
    @api thecategory;
    connectedCallback(){
        getArticles().then(response=>{
            let accountContractArray = [];
            //add each row data in array using for loop
            response.forEach(accountContract => {
                let accountContractRow = {};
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
           
        });
    }

}
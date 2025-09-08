import { LightningElement,api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import linkData from '@salesforce/apex/CustomerCountryPriceChangeController.linkData';
import { CloseActionScreenEvent } from 'lightning/actions';
export default class CustomerCountryPriceChangeLWC extends LightningElement {
    @api recordId;
    // fileData
    fileName
    columns = [];
    showData = true;
    dataAcctual
    openfileUpload(event) {
        // this.fileData = {};
        this.fileName = '';
        this.showData = true;
        const file = event.target.files[0]
        this.read(file);
    }
    async read(file) {
        try {
            const result = await this.load(file);
            console.log("#### result = "+JSON.stringify(result));
            // execute the logic for parsing the uploaded csv file
            
            this.parseCSV(result);
        } catch (e) {
            this.error = e;
        }
    }
    async load(file) {
        return new Promise((resolve, reject) => {
            const reader = new FileReader();

            reader.onload = () => {
                //console.log("#### reader.result = "+JSON.stringify(reader.result));
                resolve(reader.result);
            };
            reader.onerror = () => {
                //console.log("#### reader.error = "+JSON.stringify(reader.error));
                reject(reader.error);
            };
            //console.log("#### file = "+JSON.stringify(file));
            // this.fileData = {
            //     'filename': file.name,
            //     'recordId': this.recordId
            // }
            this.fileName = file.name;
            reader.readAsText(file);
        });
    }
    parseCSV(csvFile){
        // parse the csv file and treat each line as one item of an array
        const lines = csvFile.split(/\r\n|\n/);
        // parse the first line containing the csv column headers
        const headers = lines[0].split(',');
        console.log("#### headers = "+JSON.stringify(headers));
        // iterate through csv headers and transform them to column format supported by the datatable
        this.columns = headers.map((header) => {

          return { label: header, fieldName: 'AccountId' };
        });
        //console.log("#### this.columns = "+JSON.stringify(this.columns));
        // const data = [];
        const dataAcctual = [];
        // iterate through csv file rows and transform them to format supported by the datatable
        lines.forEach((line, i) => {
            if (i === 0) return;
        
            const obj = {};
            const currentline = line.split(',');
        
            for (let j = 0; j < headers.length; j++) {
                if('Accounts__c' == headers[j] || headers[j] == 'AccountId'){
                    obj['AccountId'] = currentline[j];
                    // obj['CountryPriceOverrideId'] = this.recordId;
                }          
            }
            if(obj.AccountId){
                // data.push(obj);
                dataAcctual.push(obj.AccountId);
            }
        });
        // this.fileData.data = data;
        let dataToPass = {
            'AccountIds' : dataAcctual,
            'CountryPriceOverrideId' : this.recordId
        };
        this.dataAcctual = dataToPass;
        // console.log(JSON.stringify(this.fileData));
        let columns = this.columns;
        columns.push({label: 'Country Price Override', fieldName: 'CountryPriceOverrideId' });
        this.columns = columns;
        this.showData = false;
    }
    handleSubmit(){
        console.log(JSON.stringify(this.dataAcctual));
        this.showData = true;        
        linkData({ recordList: this.dataAcctual })
		.then(result => {
            let title = this.fileName+ ' uploaded successfully!!';           
            this.toast(title,'success')
		})
		.catch(error => {
            let title = this.fileName+ ' uploaded failed!!';

            this.toast(title,'error')
		})
    }

    toast(title,variant){
        const toastEvent = new ShowToastEvent({
            title, 
            variant: variant
        })
        this.dispatchEvent(toastEvent);
        this.dispatchEvent(new CloseActionScreenEvent());
    }
}
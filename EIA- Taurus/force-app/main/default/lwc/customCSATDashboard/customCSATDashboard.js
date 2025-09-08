import { LightningElement, api, track, wire } from 'lwc';
import chartjs from "@salesforce/resourceUrl/chartJSCCA";
import gaugejs from "@salesforce/resourceUrl/tsGaugeCCA";
import getCSATRecord from '@salesforce/apex/NPSCSATController.getCSATRecord';
import { loadScript } from 'lightning/platformResourceLoader';
 
export default class CSATGaugeChart extends LightningElement {
  @api recordid; 
  @track CSATResult;

  //@api parentrecordid;


  @wire(getCSATRecord, {accid:'$recordid'})
  wiredAccounts({data, error}){
    console.log('ParentId', this.parentrecordid);
    console.log('Bhupendra',data);
    console.log('BhupendraRecordId',this.recordid);
    if(data || data==0){
          this.CSATResult = data;
          this.error = undefined;
          this.showChart();
      }else if (error) {
          this.error = error;
          this.CSATResult = undefined;
      }
  }
    gaugeConfig = {
        type: "tsgauge",
        data: {
          datasets: [
            {
              backgroundColor: [
                "#c23934",
                "#ff9900",
                "#ffcc00",
                "#669900",
                "#027e46"
              ],
              borderWidth: 0,
              gaugeData: {
                value: 7777,
                valueColor: "#ff7143"
              },
              label: "NPS Dataset",
              gaugeLimits: [0, 20, 40, 60, 80, 100]
            }
          ],
          value: "Score"
        },
        options: {
          events: [],
          showMarkers: true
        }
      };
async showChart(){
   
    if (!this.isChartJsInitialized) {
    
     await loadScript(this, chartjs);
     await loadScript(this, gaugejs);
    } else {
      return;
    }
    this.isChartJsInitialized = true;
    try {
       
      this.gaugeConfig.data.datasets[0].gaugeData.value = this.score;
      this.gaugeConfig.data.datasets[0].gaugeData.valueColor =
        this.calculateValueColor();
      const canvas = document.createElement("canvas");
      this.refs.chart.appendChild(canvas);
      const ctx = canvas.getContext("2d");
      this.chart = new window.Chart(ctx, this.gaugeConfig);
      
      
      //if (this.npsResult == undefined) {
        //this.setGaugeValue(0);
     // } else {
        
        //this.setGaugeValue(npsResult);
     // }
     //this.setGaugeValue(-10);
     //this.changeScoreValue();
     this.setCSATValues();
    } catch (error) {
      this.error = error;
    }
  }

  setCSATValues(){

    if (this.CSATResult !== undefined) {
      this.setGaugeValue(this.CSATResult);
    }
    else {
      this.setGaugeValue(0);
    }
    //this.setGaugeValue(10);
  }

  disconnectedCallback() {
    if (this.timerId) clearTimeout(this.timerId);
  }

  changeScoreValue() {
    this.timerId = setTimeout(() => {
      if (this.timerId) clearTimeout(this.timerId);
      if (this.score < 100) {
        this.setGaugeValue(this.score+this.CSATResult);
      } else {
        this.setGaugeValue(0);
      }
      this.changeScoreValue();
    }, 4000);
  }

  calculateValueColor() {
    return this.score < 20
      ? "#c23934"
      : this.score < 40
      ? "#ff9900"
      : this.score < 60
      ? "#ffcc00"
      : this.score < 80
      ? "#669900"
      : "#027e46";
  }

  setGaugeValue(value) {
    if (this.score !== value) {
      this.score = value;
      this.gaugeConfig.data.datasets[0].gaugeData.value = value+'%';
      this.gaugeConfig.data.datasets[0].gaugeData.valueColor =
        this.calculateValueColor();
      this.chart.update();
    }
  }

  disconnectedCallback() {
    if (this.timerId) clearTimeout(this.timerId);
  }

}
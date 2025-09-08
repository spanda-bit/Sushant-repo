import { LightningElement, api, track } from "lwc";
import getProfessionals from "@salesforce/apex/RelatedProfessionalsController.getProfessionals";
import COUNTRY_ICONS from "@salesforce/resourceUrl/country_flags";

export default class RelatedProfessionals extends LightningElement {
    @api recordId;
    professionals;
    error;
    allPopsCount = 0;
    @track tableData = [];
    isLoaded = false;

    get title() {
        return "Professionals (" + this.allPopsCount + ")";
    }

    get noPops() {
        return this.isLoaded && this.tableData.length === 0;
    }

    async connectedCallback() {
        this.fetchAndSetData();
    }

    async fetchAndSetData() {
        this.professionals = await getProfessionals({ accountId: this.recordId });
        this.setTableData();
        this.isLoaded = true;
    }

    setTableData() {
        let result = [];
        Object.keys(this.professionals).forEach((country) => {
            let countryData = [];
            let countrySummary = this.professionals[country];
            this.allPopsCount += countrySummary.popsCount;
            countrySummary.byStatus.forEach((record) => {
                countryData.push({
                    status: record.status,
                    counter: record.counter
                });
            });

            result.push({
                country: country,
                popsCount: countrySummary.popsCount,
                data: countryData,
                flagUrl: countrySummary.isoCode2
                    ? COUNTRY_ICONS + "/country-flags/" + countrySummary.isoCode2 + ".png"
                    : ""
            });
        });

        this.tableData = result;
    }
}
import { application } from "controllers/application"

import AutosaveController from "controllers/autosave_controller"
application.register("autosave", AutosaveController)

import LeadFilterController from "controllers/lead_filter_controller"
application.register("lead-filter", LeadFilterController)

import BulkSelectController from "controllers/bulk_select_controller"
application.register("bulk-select", BulkSelectController)

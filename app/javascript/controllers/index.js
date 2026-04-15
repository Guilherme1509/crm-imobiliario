import { application } from "controllers/application"

import AutosaveController from "controllers/autosave_controller"
application.register("autosave", AutosaveController)

import LeadFilterController from "controllers/lead_filter_controller"
application.register("lead-filter", LeadFilterController)

import BulkSelectController from "controllers/bulk_select_controller"
application.register("bulk-select", BulkSelectController)

import FunnelController from "controllers/funnel_controller"
application.register("funnel", FunnelController)

import NotificationsController from "./notifications_controller"
import LeadRealtimeController from "./lead_realtime_controller"

application.register("notifications", NotificationsController)
application.register("lead-realtime", LeadRealtimeController)

import PushPermissionController from "./push_permission_controller"
application.register("push-permission", PushPermissionController)

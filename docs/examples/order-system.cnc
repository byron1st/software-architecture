// Types: the vocabulary of this view
component Client "client"
component Service "service"
component Task "in-process"
component Datastore "datastore" { styles { fill: "#E8F0FE"  stroke: "#1A73E8" } }

connector Https "HTTPS" { role client initiator  role server responder }
connector Sql "SQL" { role accessor initiator  role store responder }
connector EventBus "Event Bus" {
  caption "pub/sub"
  styles { dash: dashed }
  role publisher initiator [1..*]
  role subscriber responder [*]
}

// Instances: what exists while the system runs
Web : Client "Web Client" { port orders }

OrderSvc : Service "Order Service" {
  port orders { desc "POST /orders, GET /orders/{id}" }
  port db
  port events

  Handler : Task "Order Handler" { port orders  port db }
  Relay : Task "Outbox Relay" { port db  port events }

  bind orders -> Handler.orders
  bind db -> Handler.db
  bind db -> Relay.db
  bind events -> Relay.events
}

OrderDB : Datastore "Order DB" { port sql }
Mail : Service "Mail Service" { port events }
Stock : Service "Stock Service" { port events }

// Connections
Web.orders  -[orderApi : Https]-> OrderSvc.orders
OrderSvc.db -[orderData : Sql]->  OrderDB.sql

orderEvents : EventBus
attach OrderSvc.events          -- orderEvents.publisher
attach Mail.events, Stock.events -- orderEvents.subscriber

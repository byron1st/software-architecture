# C&C views

A C&C (Component-and-Connector) view shows a system as it runs: which elements exist at run time, and how they interact. This page says what that means in this repository, which concepts the C&C Diagram DSL gives you, and what belongs in a view.

The idea comes from *Documenting Software Architectures: Views and Beyond* by Paul Clements et al. Where this repository is stricter than the general idea, the text says so.

## What it is for

One structure cannot answer every question about a system, so architects document several views. A module view shows how the code is divided. An allocation view shows where software is deployed. A C&C view shows the running system, so it answers questions like these:

- What takes part when an order is placed, and in what way does each part talk to the next?
- What stops working when the event bus is down?
- Which components touch the order database?
- Where do calls wait for an answer, and where do they not?

These are also the questions behind runtime qualities such as performance, availability, and security.

The test for whether something belongs in the view is: **at run time, can you point at an instance of it, and does it interact with other elements?** A service passes. A Go package does not, and neither does a Kubernetes cluster.

## An example

![A web client calls an order service over HTTPS. The order service uses an order database over SQL and publishes to an event bus that a mail service and a stock service subscribe to.](images/order-system.svg)

Rectangles are components and rounded boxes are connectors. A ■ is a port, a ○ is a role, and a blue dotted line is a binding. The source is [order-system.cnc](examples/order-system.cnc). The sections below refer to it.

## Concepts

| Concept | Meaning | In the example |
| --- | --- | --- |
| Component | A unit of processing or a data store that exists at run time | `OrderSvc`, `OrderDB` |
| Connector | A pathway of interaction between components | `orderApi`, `orderEvents` |
| Port | An interface of a component | `OrderSvc.orders` |
| Role | A place to take part in a connector | `orderEvents.publisher` |
| Attachment | A link between a port and a role | `attach OrderSvc.events -- orderEvents.publisher` |
| Binding | Delegation from the port of a composite component to a port inside it | `bind orders -> Handler.orders` |

### Connectors are elements, not lines

In many diagrams a connection is an arrow with a label. In a C&C view it is an element of its own, with a type, roles, and properties. "HTTPS request" and "event on a bus" fail, scale, and wait in different ways, and an arrow hides that.

So components never touch each other directly, and the DSL has no syntax for it. A component's port attaches to a connector's role, always.

It also means a connector can have more than two ends. `orderEvents` is one connector with one publisher and two subscribers, not two arrows.

### Ports and roles

A port belongs to a component and says "this is one interface through which I deal with others". A role belongs to a connector type and says "this interaction needs someone to play this part".

Role names therefore come in sets that belong to the mechanism: `client` and `server`, `publisher` and `subscriber`, `accessor` and `store`. Use nouns for the part played, not verbs for what happens.

### Direction: who starts it

Every role is an `initiator` or a `responder`. The initiator is the side that starts the interaction, **not the side the data comes from**. A service that only reads from a database is still the initiator, because it sends the query.

Stating this is required in the DSL. It is a choice of this DSL: the two directions often differ, and a single arrowhead leaves the reader to guess which one is meant.

Ports have no direction. A port takes the direction of the roles it attaches to.

### Types and instances

`Service` and `Https` are types; `OrderSvc` and `orderApi` are instances. Types define ports or roles, properties, and styles once, so everything of one kind looks the same and carries the same properties. The types of a view are its vocabulary: a reader who knows them can read the whole diagram.

### Composites

A component can hold components of its own. `OrderSvc` shows its handler and its outbox relay. The outside still sees only the ports of `OrderSvc`, and `bind` says which inner component stands behind each one. Connections never cross the border of a composite in any other way.

## Rules this repository follows

The skills apply these when they choose what goes into a view. You can ask for something else; they draw it and add a note.

- **One interface, one port and one connector.** Twenty HTTP routes on one server are one port and one connector. The routes go into the port's `desc`.
- **One connector type per mechanism.** Use HTTPS, gRPC, SQL, or Event Bus. Avoid types such as `uses` or `link`, which say nothing about how the interaction works.
- **A message broker is a connector** unless the broker itself is what the view is about.
- **Neighbors have the same granularity.** Finer elements go inside a composite.
- **Replicas are one instance** with a `replicas` property.

What stays out:

| Element | Where it belongs |
| --- | --- |
| Packages, classes, layers | A module view |
| Clusters, VPCs, container images | An allocation view, or a property such as `runtime_env = "EKS"` |
| People | The context view. In a C&C view, draw the client application they use |

## Working with C&C views

- To draw or review one, use the [`cnc-view-authoring`](../plugins/software-architecture/skills/cnc-view-authoring/SKILL.md) skill.
- To recover one from existing code, use the [`cnc-view-reconstruction`](../plugins/software-architecture/skills/cnc-view-reconstruction/SKILL.md) skill.
- The full grammar is in the [DSL reference](../plugins/software-architecture/skills/cnc-view-authoring/references/dsl.md).
- [DiagramPad for Orca](https://github.com/byron1st/diagrampad-orca-plugin) edits `.cnc` files and `cnc` blocks in Markdown with a live preview, and exports SVG and PNG. The picture above was drawn by its renderer.

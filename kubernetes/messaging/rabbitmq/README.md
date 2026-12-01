# RabbitMQ

Planned: RabbitMQ Cluster Operator + shared broker in `platform-messaging`.

Isolation model: virtual host `/{env}/{service}` + user + permissions.

Topology Operator can be added when declarative vhosts/queues become numerous. Applications for the operator/broker will be added under `kubernetes/clusters/internal/applications/` when Messenger / Desk need them.

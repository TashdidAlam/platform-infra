package main

import rego.v1

required_tags := {"Project", "Layer", "ManagedBy"}

admin_ports := {22, 3389}

anywhere := {"0.0.0.0/0", "::/0"}

changed contains resource if {
	some resource in input.resource_changes
	resource.mode == "managed"
	some action in resource.change.actions
	action in {"create", "update"}
}

deny contains msg if {
	some resource in changed
	is_object(resource.change.after.tags_all)
	missing := required_tags - object.keys(resource.change.after.tags_all)
	count(missing) > 0
	msg := sprintf("%s: missing tags %v", [resource.address, sort(missing)])
}

deny contains msg if {
	some resource in changed
	resource.type == "aws_nat_gateway"
	msg := sprintf("%s: NAT gateways are not allowed, they cost money every hour", [resource.address])
}

deny contains msg if {
	some resource in changed
	some rule in ingress_rules(resource)
	some cidr in rule.cidrs
	cidr in anywhere
	some port in admin_ports
	covers(rule, port)
	msg := sprintf("%s: port %d must not be open to the internet", [resource.address, port])
}

covers(rule, _) if rule.protocol == "-1"

covers(rule, port) if {
	rule.from <= port
	port <= rule.to
}

ingress_rules(resource) := [rule] if {
	resource.type == "aws_vpc_security_group_ingress_rule"
	after := resource.change.after
	rule := {
		"protocol": after.ip_protocol,
		"from": after.from_port,
		"to": after.to_port,
		"cidrs": [cidr | some cidr in [after.cidr_ipv4, after.cidr_ipv6]; cidr != null],
	}
} else := [rule] if {
	resource.type == "aws_security_group_rule"
	resource.change.after.type == "ingress"
	rule := inline_rule(resource.change.after)
} else := [inline_rule(rule) |
	some rule in resource.change.after.ingress
] if {
	resource.type in {"aws_security_group", "aws_default_security_group"}
	is_array(resource.change.after.ingress)
} else := []

inline_rule(rule) := {
	"protocol": rule.protocol,
	"from": rule.from_port,
	"to": rule.to_port,
	"cidrs": array.concat(list(rule, "cidr_blocks"), list(rule, "ipv6_cidr_blocks")),
}

list(rule, key) := rule[key] if {
	is_array(rule[key])
} else := []

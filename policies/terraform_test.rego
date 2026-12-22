package main

import rego.v1

good_tags := {"Project": "p", "Layer": "platform", "ManagedBy": "terraform"}

plan(type, after) := {"resource_changes": [{
	"address": "test.this",
	"mode": "managed",
	"type": type,
	"change": {"actions": ["create"], "after": after},
}]}

rule(from, to, protocol, cidr) := {
	"ip_protocol": protocol,
	"from_port": from,
	"to_port": to,
	"cidr_ipv4": cidr,
	"cidr_ipv6": null,
	"tags_all": good_tags,
}

test_tagged_resource_passes if {
	count(deny) == 0 with input as plan("aws_vpc", {"tags_all": good_tags})
}

test_missing_tag_is_denied if {
	count(deny) == 1 with input as plan("aws_vpc", {"tags_all": {"Project": "p"}})
}

test_nat_gateway_is_denied if {
	count(deny) == 1 with input as plan("aws_nat_gateway", {"tags_all": good_tags})
}

test_public_http_passes if {
	count(deny) == 0 with input as plan("aws_vpc_security_group_ingress_rule", rule(80, 80, "tcp", "0.0.0.0/0"))
}

test_public_ssh_is_denied if {
	count(deny) == 1 with input as plan("aws_vpc_security_group_ingress_rule", rule(22, 22, "tcp", "0.0.0.0/0"))
}

test_private_ssh_passes if {
	count(deny) == 0 with input as plan("aws_vpc_security_group_ingress_rule", rule(22, 22, "tcp", "10.0.0.0/8"))
}

test_wide_port_range_is_denied if {
	count(deny) == 2 with input as plan("aws_vpc_security_group_ingress_rule", rule(0, 65535, "tcp", "0.0.0.0/0"))
}

test_all_protocols_is_denied if {
	count(deny) == 2 with input as plan("aws_vpc_security_group_ingress_rule", rule(null, null, "-1", "0.0.0.0/0"))
}

test_inline_ssh_rule_is_denied if {
	count(deny) == 1 with input as plan("aws_security_group", {
		"tags_all": good_tags,
		"ingress": [{
			"protocol": "tcp", "from_port": 22, "to_port": 22,
			"cidr_blocks": [], "ipv6_cidr_blocks": ["::/0"],
		}],
	})
}

test_separate_ssh_rule_is_denied if {
	count(deny) == 1 with input as plan("aws_security_group_rule", {
		"type": "ingress", "protocol": "tcp", "from_port": 22, "to_port": 22,
		"cidr_blocks": ["0.0.0.0/0"], "ipv6_cidr_blocks": null,
	})
}

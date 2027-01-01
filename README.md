# WebbPulse-Mail

Terraform for WebbPulse's email. It receives mail sent to webbpulse.com and the WebbPulse product domains with Amazon SES, forwards it to a mailbox, and provides the SMTP user that lets Gmail send as a webbpulse.com address. It also keeps a few store-only test inboxes that product end to end tests read.

There is one environment, production, in the WebbPulse Mail account (007773500034). State and applies run on the WebbPulse Terraform control plane, in the workspace WebbPulse-Mail.

## Layout

- `terraform/main.tf`: the webbpulse.com SES identity with Easy DKIM (`ses-mail-domain`, `record_mode = "dkim_only"`). Only the three DKIM CNAMEs are written, through `WebbPulse-Mail-Route53`. MX, SPF, DMARC and MAIL FROM records live in WebbPulse-Platform `locals_dns.tf`; the `zone_owner_records` output lists what that root needs.
- `terraform/inbound.tf`: the inbound bucket (SSE-S3, 30-day expiry, SES-only put scoped by source account and rule set) and the active receipt rule set with one catch-all rule for `webbpulse.com`, `terraform.webbpulse.com` and every product domain. The rule matches every address on those domains, plus-addressed ones included, scans for spam and viruses, writes to S3, then invokes the forwarder asynchronously.
- `terraform/product_domains.tf`: the product domains whose mail this account receives. Each has an SES identity here, three Easy DKIM CNAMEs and an apex MX, written into the product's own zone through its `WebbPulse-Mail-Route53-<Product>` role. SPF, DMARC and MAIL FROM stay with the product. To add a domain, have WebbPulse-Platform add the writer role, then add a `product_domains` entry, a provider alias in `providers.tf` and a `product-mail-records` module call. `terraform.webbpulse.com` is only a recipient: its parent identity covers it and Platform writes its MX.
- `terraform/forwarder.tf`: the `ses-forwarder` Lambda. Routing lives in the SSM parameter named by the `forwarder_routes_parameter_name` output; edit it in place to add routes, no deploy needed. Test inbox addresses are passed as its store-only list, so no route or default can forward them.
- `terraform/test_inbox.tf`: store-only test inboxes from `test_inboxes`, one per product e2e, such as `flagvane-staging@webbpulse.com`. Each has a receipt rule ahead of the catch-all that writes to `test-inbox/<key>/` and stops, so the forwarder never runs for it, plus a reader role that the listed e2e principals assume to list and get objects under that prefix only. Test mail expires after `test_inbox_retention_days` (1 by default). The `test_inboxes` output carries the address, bucket, region, prefix and reader role ARN a product needs.
- `terraform/notifications.tf`: configuration set, SNS topic for bounce, complaint and reject events, identity notification topics, and reputation alarms.
- `terraform/smtp.tf`: the IAM user for Gmail send-as, allowed only `ses:SendRawEmail` with `ses:FromAddress` matching `*@webbpulse.com`.

Only one receipt rule set can be active per account and region. This account's us-west-2 rule set belongs to this root; never activate another one here, and never apply this root's rule set in another product's account.

## Changing it

Branch from `main` and open a pull request into `main`; there is no staging. CI checks formatting, validity, lint, workflows and dependency pins, and `all-checks-passed` combines them. The control plane posts a speculative plan on the pull request. Read it before merging, because a merge applies it.

To run the Terraform checks locally, you need access to the module registry at `terraform.webbpulse.com`:

```
cd terraform
terraform fmt -check -recursive
terraform init -backend=false -lockfile=readonly
terraform validate
tflint --init && tflint
```

## Rotating the SMTP credential

The SMTP user's access key is never created by Terraform, so it never reaches state.

1. Create a second access key for `webbpulse-mail-smtp` in the mail account.
2. Derive the SES SMTP password from the secret key with the SigV4 SMTP derivation for us-west-2 (AWS documents the algorithm under "Obtaining Amazon SES SMTP credentials").
3. Write the access key id as the username and the derived password into the 1Password item `WebbPulse Mail SMTP` in the `WebbPulse Platform` vault, straight from the command's output, never through a terminal transcript.
4. Update the Gmail "Send mail as" entry for each address to the new username and password (`email-smtp.us-west-2.amazonaws.com`, port 587, TLS).
5. Send a test message from Gmail as the address, then deactivate and delete the old key.

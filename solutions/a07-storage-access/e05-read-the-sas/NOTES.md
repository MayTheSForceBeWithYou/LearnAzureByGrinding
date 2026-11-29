# Notes

**Why it is correct.** Field names follow the service SAS query string. Token A is a blob read SAS with an IP and HTTPS-only window. Token B is bound to stored access policy `read1` (`si`) on a container. Token C is container read/write/list and allows HTTP.

**Numbers / SKUs.** No SKU. Signatures are fake; the fixture `NOTE.md` says so.

**Alternatives.** Account SAS uses `ss`/`srt` instead of `sr`; these strings are service SAS.

**The usual mistake.** Treating Token B as having its own `sp`/`se` (those live on the named policy) or reading `sr=c` as a blob.

extends RefCounted
## Sumber angka acak mesin lokal. Pengganti untuk uji cukup punya intn(n) yang sama.


## 0..n-1, merata (seperti math/rand/v2 IntN).
func intn(n: int) -> int:
	return randi_range(0, n - 1)

{
  runCommand,
  writeTextDir,
  symlinkJoin,
  kani,
}:

let
  crate = symlinkJoin {
    name = "kani-test-crate";
    paths = [
      (writeTextDir "Cargo.toml" ''
        [package]
        name = "proofs"
        version = "0.1.0"
        edition = "2021"
      '')
      (writeTextDir "src/lib.rs" ''
        pub fn midpoint(a: u32, b: u32) -> u32 {
            a / 2 + b / 2 + (a % 2 + b % 2) / 2
        }

        pub fn naive_midpoint(a: u32, b: u32) -> Option<u32> {
            a.checked_add(b).map(|s| s / 2)
        }

        #[cfg(kani)]
        mod proofs {
            use super::*;

            #[kani::proof]
            fn midpoint_in_range() {
                let (a, b): (u32, u32) = (kani::any(), kani::any());
                let m = midpoint(a, b);
                assert!(m >= a.min(b) && m <= a.max(b));
            }

            #[kani::proof]
            #[kani::unwind(5)]
            fn vec_push_pop() {
                let n: usize = kani::any();
                kani::assume(n <= 3);
                let mut v = Vec::new();
                for i in 0..n {
                    v.push(i as u8);
                }
                assert_eq!(v.len(), n);
                if n > 0 {
                    assert_eq!(v.pop(), Some((n - 1) as u8));
                } else {
                    assert_eq!(v.pop(), None);
                }
            }

            // Fails: the sum overflows for large inputs, so `unwrap` panics.
            #[kani::proof]
            fn naive_midpoint_never_none() {
                let (a, b): (u32, u32) = (kani::any(), kani::any());
                naive_midpoint(a, b).unwrap();
            }
        }
      '')
    ];
  };
in
runCommand "kani-test-proofs" { nativeBuildInputs = [ kani ]; } ''
  cp -rL --no-preserve=mode ${crate} proofs
  cd proofs
  export HOME=$TMPDIR
  # One harness must fail, so cargo-kani exits non-zero; the summary is checked instead.
  cargo-kani kani 2>&1 | tee log || true
  grep -qF 'Complete - 2 successfully verified harnesses, 1 failures, 3 total.' log
  grep -qF 'Failed Checks: called `Option::unwrap()` on a `None` value' log
  touch $out
''

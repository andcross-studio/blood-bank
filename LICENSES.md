# Licences

**Blood Bank** is given to the public domain under [CC0 1.0](LICENSE). Use it for anything; you need not ask or name us.

**Taken from others: no code.** The idea of a live view with optimistic writes over kept data comes from [TanStack DB](https://tanstack.com/db). The queue and the box in `bank/lane.blood` are a ring and a triple buffer, both well known, and
written for this. The tests that cut a save short have the three steps, set up, run and verify, that Blood's simulated disk asks for.

**A program you build with Blood** holds parts of Blood's standard library, which is under the MIT licence. If you hand such a program on, keep this notice with it:

> MIT License
>
> Copyright (c) 2026 Anomaly
>
> Permission is hereby granted, free of charge, to any person obtaining a copy
> of this software and associated documentation files (the "Software"), to deal
> in the Software without restriction, including without limitation the rights
> to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
> copies of the Software, and to permit persons to whom the Software is
> furnished to do so, subject to the following conditions:
>
> The above copyright notice and this permission notice shall be included in all
> copies or substantial portions of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
> IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
> FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
> AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
> LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
> OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
> SOFTWARE.

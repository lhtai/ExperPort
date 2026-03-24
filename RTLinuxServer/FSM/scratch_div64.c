#if !defined(div_long_long_rem) 
#  if defined(__i386__)
/*
 * (long)X = ((long long)divs) / (long)div
 * (long)rem = ((long long)divs) % (long)div
 *
 * Warning, this will do an exception if X overflows.
 */
#    define div_long_long_rem(divs,div,rem) div_ll_X_l_rem(divs,div,rem)

extern inline long
div_ll_X_l_rem(long long divs, long div, long *rem)
{
        long dum2;
      __asm__("divl %2":"=a"(dum2), "=d"(*rem)
      : "rm"(div), "A"(divs));

        return dum2;

}
#  else /* !i386 */
#    define div_long_long_rem(a,b,c) lldiv(a,b,c)
#  endif /* i386 */
#endif /* !defined(div_long_long_rem) */


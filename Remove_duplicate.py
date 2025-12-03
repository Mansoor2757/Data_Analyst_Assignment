def remove_duplicates(s):
    result = ""
    for ch in s:
        if ch not in result:
            result += ch
    return result
remove_dup=input()
print(remove_duplicates(remove_dup))

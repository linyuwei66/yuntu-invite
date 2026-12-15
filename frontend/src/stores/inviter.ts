import { defineStore } from 'pinia'
import { ref } from 'vue'

export const useInviterStore = defineStore('inviter', () => {
  const phone = ref(localStorage.getItem('inviter_phone') || '')

  function setPhone(p: string) {
    phone.value = p
    localStorage.setItem('inviter_phone', p)
  }

  function clear() {
    phone.value = ''
    localStorage.removeItem('inviter_phone')
  }

  return { phone, setPhone, clear }
})
